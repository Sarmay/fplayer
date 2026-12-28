//MIT License
//
//Copyright (c) [2019-2020] [Befovy]
//
//Permission is hereby granted, free of charge, to any person obtaining a copy
//of this software and associated documentation files (the "Software"), to deal
//in the Software without restriction, including without limitation the rights
//to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//copies of the Software, and to permit persons to whom the Software is
//furnished to do so, subject to the following conditions:
//
//The above copyright notice and this permission notice shall be included in all
//copies or substantial portions of the Software.
//
//THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//SOFTWARE.

package com.flutterplayer.fplayer;

import android.content.Context;
import android.content.res.AssetManager;
import android.graphics.Bitmap;
import android.graphics.SurfaceTexture;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import android.view.Surface;
import androidx.annotation.NonNull;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.view.TextureRegistry;
import tv.danmaku.ijk.media.player.IMediaPlayer;
import tv.danmaku.ijk.media.player.IjkEventListener;
import tv.danmaku.ijk.media.player.IjkMediaPlayer;
import tv.danmaku.ijk.media.player.misc.IMediaDataSource;

import java.io.*;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

public class FPlayer implements MethodChannel.MethodCallHandler, IjkEventListener, IMediaPlayer.OnSnapShotListener {

    final private static AtomicInteger atomicId = new AtomicInteger(0);

    final private static int idle = 0;
    final private static int initialized = 1;
    final private static int asyncPreparing = 2;
    final private static int prepared = 3;
    @SuppressWarnings("unused")
    final private static int started = 4;
    final private static int paused = 5;
    final private static int completed = 6;
    final private static int stopped = 7;
    @SuppressWarnings("unused")
    final private static int error = 8;
    final private static int end = 9;

    final private int mPlayerId;
    final private IjkMediaPlayer mIjkMediaPlayer;
    final private FEngine mEngine;
    // non-local field prevent GC
    final private EventChannel mEventChannel;

    // non-local field prevent GC
    final private MethodChannel mMethodChannel;

    final private QueuingEventSink mEventSink = new QueuingEventSink();
    final private HostOption mHostOptions = new HostOption();

    private int mState;
    private int mRotate = -1;
    private int mWidth = 0;
    private int mHeight = 0;
    private TextureRegistry.SurfaceTextureEntry mSurfaceTextureEntry;
    private SurfaceTexture mSurfaceTexture;
    private Surface mSurface;
    private volatile boolean mReleased;
    private volatile boolean mIgnoringEvents = false;
    final private boolean mJustSurface;
    final private Handler mMainHandler = new Handler(Looper.getMainLooper());
    final private ExecutorService mNativeExecutor;
    // Accessed only on mNativeExecutor to replay per-source options if setDataSource retries after a stale error.
    final private Map<Integer, Map<String, Object>> mNativeOptions = new HashMap<>();

    FPlayer(@NonNull FEngine engine, boolean justSurface) {
        mEngine = engine;
        mPlayerId = atomicId.incrementAndGet();
        mState = 0;
        mJustSurface = justSurface;
        if (justSurface) {
            mIjkMediaPlayer = null;
            mEventChannel = null;
            mMethodChannel = null;
            mNativeExecutor = null;
        } else {
            mNativeExecutor = Executors.newSingleThreadExecutor(r -> {
                Thread t = new Thread(r, "fplayer-native-" + mPlayerId);
                t.setDaemon(true);
                return t;
            });
            mIjkMediaPlayer = new IjkMediaPlayer();
            mIjkMediaPlayer.addIjkEventListener(this);
            applyRequiredPlayerOptions();

            // IjkMediaPlayer.native_setLogLevel(IjkMediaPlayer.IJK_LOG_INFO);
            mMethodChannel = new MethodChannel(mEngine.messenger(), "befovy.com/fijkplayer/" + mPlayerId);
            mMethodChannel.setMethodCallHandler(this);
            mIjkMediaPlayer.setOnSnapShotListener(this);

            mEventChannel = new EventChannel(mEngine.messenger(), "befovy.com/fijkplayer/event/" + mPlayerId);
            mEventChannel.setStreamHandler(new EventChannel.StreamHandler() {
                @Override
                public void onListen(Object o, EventChannel.EventSink eventSink) {
                    mEventSink.setDelegate(eventSink);
                }

                @Override
                public void onCancel(Object o) {
                    mEventSink.setDelegate(null);
                }
            });
        }
    }

    int getPlayerId() {
        return mPlayerId;
    }

    private void applyRequiredPlayerOptions() {
        if (mIjkMediaPlayer == null) {
            return;
        }
        mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "enable-position-notify", 1);
        mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "start-on-prepared", 0);
    }

    long setupSurface() {
        if (mSurfaceTextureEntry == null) {
            TextureRegistry.SurfaceTextureEntry surfaceTextureEntry = mEngine.createSurfaceEntry();
            mSurfaceTextureEntry = surfaceTextureEntry;
            if (surfaceTextureEntry != null) {
                mSurfaceTexture = surfaceTextureEntry.surfaceTexture();
                mSurface = new Surface(mSurfaceTexture);
            }
            if (!mJustSurface) {
                mIjkMediaPlayer.setSurface(mSurface);
            }
        }
        if (mSurfaceTextureEntry != null)
            return mSurfaceTextureEntry.id();
        else {
            Log.e("FIJKPLAYER", "setup surface, null SurfaceTextureEntry");
            return 0;
        }
    }

    void release() {
        if (mReleased)
            return;
        mReleased = true;
        mIgnoringEvents = true;
        final IjkMediaPlayer player = mIjkMediaPlayer;
        final TextureRegistry.SurfaceTextureEntry entry = mSurfaceTextureEntry;
        final Surface surface = mSurface;
        mSurfaceTextureEntry = null;
        mSurfaceTexture = null;
        mSurface = null;
        if (!mJustSurface) {
            try {
                handleEvent(PLAYBACK_STATE_CHANGED, end, mState, null, true);
            } catch (Throwable ignored) {
            }
            if (mMethodChannel != null) {
                mMethodChannel.setMethodCallHandler(null);
            }
            if (mEventChannel != null) {
                mEventChannel.setStreamHandler(null);
            }
        }
        final Runnable releaseSurfaces = () -> {
            if (surface != null) {
                try {
                    surface.release();
                } catch (Throwable ignored) {
                }
            }
            // Only release SurfaceTextureEntry; it owns and releases the underlying SurfaceTexture.
            if (entry != null) {
                try {
                    entry.release();
                } catch (Throwable ignored) {
                }
            }
        };
        if (!mJustSurface && player != null && mNativeExecutor != null) {
            mNativeExecutor.execute(() -> {
                try {
                    player.setSurface(null);
                } catch (Throwable ignored) {
                }
                try {
                    player.release();
                } catch (Throwable t) {
                    Log.w("FIJKPLAYER", "player release error", t);
                } finally {
                    mMainHandler.post(releaseSurfaces);
                }
            });
            mNativeExecutor.shutdown();
        } else {
            releaseSurfaces.run();
        }
    }

    /**
     * Synchronously (bounded) detaches the native surface and releases the
     * player during FlutterEngine detachment so Mali/GLES threads cannot touch
     * a destroyed TextureRegistry mutex after onDetachedFromEngine returns.
     */
    void releaseSyncForEngineDetach() {
        if (mReleased) {
            return;
        }
        mReleased = true;
        mIgnoringEvents = true;
        final IjkMediaPlayer player = mIjkMediaPlayer;
        final TextureRegistry.SurfaceTextureEntry entry = mSurfaceTextureEntry;
        final Surface surface = mSurface;
        mSurfaceTextureEntry = null;
        mSurfaceTexture = null;
        mSurface = null;
        if (!mJustSurface) {
            try {
                handleEvent(PLAYBACK_STATE_CHANGED, end, mState, null, true);
            } catch (Throwable ignored) {
            }
            if (mMethodChannel != null) {
                mMethodChannel.setMethodCallHandler(null);
            }
            if (mEventChannel != null) {
                mEventChannel.setStreamHandler(null);
            }
        }
        if (!mJustSurface && player != null && mNativeExecutor != null) {
            try {
                Future<?> releaseFuture = mNativeExecutor.submit(() -> {
                    try {
                        player.setSurface(null);
                    } catch (Throwable ignored) {
                    }
                    try {
                        player.release();
                    } catch (Throwable t) {
                        Log.w("FIJKPLAYER", "player detach release error", t);
                    }
                });
                releaseFuture.get(800, TimeUnit.MILLISECONDS);
            } catch (Throwable t) {
                Log.w("FIJKPLAYER", "timed out or failed waiting for detach release", t);
            } finally {
                mNativeExecutor.shutdown();
            }
        }
        if (surface != null) {
            try {
                surface.release();
            } catch (Throwable ignored) {
            }
        }
        if (entry != null) {
            try {
                entry.release();
            } catch (Throwable ignored) {
            }
        }
    }

    private boolean isPlayable(int state) {
        return state == started || state == paused || state == completed || state == prepared;
    }

    private void onStateChanged(int newState, int oldState) {
        if (newState == started && oldState != started) {
            mEngine.onPlayingChange(1);

            if (mHostOptions.getIntOption(HostOption.REQUEST_AUDIOFOCUS, 0) == 1) {
                mEngine.audioFocus(true);
            }

            if (mHostOptions.getIntOption(HostOption.REQUEST_SCREENON, 0) == 1) {
                mEngine.setScreenOn(true);
            }
        } else if (newState != started && oldState == started) {
            mEngine.onPlayingChange(-1);

            if (mHostOptions.getIntOption(HostOption.RELEASE_AUDIOFOCUS, 0) == 1) {
                mEngine.audioFocus(false);
            }

            if (mHostOptions.getIntOption(HostOption.REQUEST_SCREENON, 0) == 1) {
                mEngine.setScreenOn(false);
            }
        }

        if (isPlayable(newState) && !isPlayable(oldState)) {
            mEngine.onPlayableChange(1);
        } else if (!isPlayable(newState) && isPlayable(oldState)) {
            mEngine.onPlayableChange(-1);
        }
    }

    private boolean isStateRegression(int newState) {
        switch (mState) {
            case idle:
                return false;
            case initialized:
                return false;
            case asyncPreparing:
                return newState == initialized;
            case prepared:
            case started:
            case paused:
            case completed:
                return newState == initialized || newState == asyncPreparing || newState == prepared;
            case stopped:
                return newState == initialized || newState == prepared;
            case error:
                return newState == initialized || newState == asyncPreparing || newState == prepared;
            case end:
                return newState != end;
            default:
                return false;
        }
    }

    private void handleEvent(int what, int arg1, int arg2, Object extra) {
        handleEvent(what, arg1, arg2, extra, false);
    }

    private void handleEvent(int what, int arg1, int arg2, Object extra, boolean allowWhenReleased) {
        if (mReleased && !allowWhenReleased) {
            return;
        }
        Map<String, Object> event = new HashMap<>();

        switch (what) {
            case PREPARED: {
                event.put("event", "prepared");
                long duration = 0;
                try {
                    if (mIjkMediaPlayer != null) {
                        duration = mIjkMediaPlayer.getDuration();
                    }
                } catch (Throwable ignored) {
                }
                event.put("duration", duration);
                mEventSink.success(event);
                break;
            }
            case PLAYBACK_STATE_CHANGED: {
                if (arg1 == mState) {
                    break;
                }
                if (isStateRegression(arg1)) {
                    Log.w("FIJKPLAYER", "ignore stale state " + arg1 + " after " + mState);
                    break;
                }
                int oldState = mState;
                mState = arg1;
                event.put("event", "state_change");
                event.put("new", arg1);
                event.put("old", oldState);
                onStateChanged(arg1, oldState);
                mEventSink.success(event);
                break;
            }
            case VIDEO_RENDERING_START:
            case AUDIO_RENDERING_START:
                event.put("event", "rendering_start");
                event.put("type", what == VIDEO_RENDERING_START ? "video" : "audio");
                mEventSink.success(event);
                break;
            case BUFFERING_START:
            case BUFFERING_END:
                event.put("event", "freeze");
                event.put("value", what == BUFFERING_START);
                mEventSink.success(event);
                break;

            // buffer / cache position
            case BUFFERING_UPDATE:
                event.put("event", "buffering");
                event.put("head", arg1);
                event.put("percent", arg2);
                mEventSink.success(event);
                break;
            case CURRENT_POSITION_UPDATE:
                event.put("event", "pos");
                event.put("pos", arg1);
                mEventSink.success(event);
                break;
            case VIDEO_ROTATION_CHANGED:
                event.put("event", "rotate");
                event.put("degree", arg1);
                mRotate = arg1;
                mEventSink.success(event);
                if (mWidth > 0 && mHeight > 0) {
                    handleEvent(VIDEO_SIZE_CHANGED, mWidth, mHeight, null);
                }
                break;
            case VIDEO_SIZE_CHANGED:
                event.put("event", "size_changed");
                if (mRotate == 0 || mRotate == 180) {
                    event.put("width", arg1);
                    event.put("height", arg2);
                    mEventSink.success(event);
                } else if (mRotate == 90 || mRotate == 270) {
                    event.put("width", arg2);
                    event.put("height", arg1);
                    mEventSink.success(event);
                }
                // default mRotate is -1 which means unknown
                // do not send event if mRotate is unknown
                mWidth = arg1;
                mHeight = arg2;
                break;
            case SEEK_COMPLETE:
                event.put("event", "seek_complete");
                event.put("pos", arg1);
                event.put("err", arg2);
                mEventSink.success(event);
                break;
            case ERROR:
                mEventSink.error(String.valueOf(arg1), extra != null ? extra.toString() : "", arg2);
                break;
            default:
                // Log.d("FLUTTER", "jonEvent:" + what);
                break;
        }
    }

    @Override
    public void onSnapShot(IMediaPlayer iMediaPlayer, Bitmap bitmap, int w, int h) {
        ByteArrayOutputStream stream = new ByteArrayOutputStream();
        bitmap.compress(Bitmap.CompressFormat.JPEG, 100, stream);
        bitmap.recycle();
        Map<String, Object> args = new HashMap<>();
        args.put("data", stream.toByteArray());
        args.put("w", w);
        args.put("h", h);
        mMethodChannel.invokeMethod("_onSnapshot", args);
    }

    @Override
    public void onEvent(IjkMediaPlayer ijkMediaPlayer, int what, int arg1, int arg2, Object extra) {
        if (mReleased || mIgnoringEvents) {
            return;
        }
        switch (what) {
            case PREPARED:
            case PLAYBACK_STATE_CHANGED:
            case BUFFERING_START:
            case BUFFERING_END:
            case BUFFERING_UPDATE:
            case VIDEO_SIZE_CHANGED:
            case ERROR:
            case VIDEO_RENDERING_START:
            case AUDIO_RENDERING_START:
            case CURRENT_POSITION_UPDATE:
            case VIDEO_ROTATION_CHANGED:
            case SEEK_COMPLETE:
                handleEvent(what, arg1, arg2, extra);
                break;
            default:
                break;
        }
    }


    private void recordNativeOption(int category, String key, Object value) {
        if (category == 0 || key == null) {
            return;
        }
        Map<String, Object> catMap = mNativeOptions.get(category);
        if (catMap == null) {
            catMap = new HashMap<>();
            mNativeOptions.put(category, catMap);
        }
        catMap.put(key, value);
    }

    private void reapplyNativeOptions(IjkMediaPlayer player) {
        for (Map.Entry<Integer, Map<String, Object>> catEntry : mNativeOptions.entrySet()) {
            int cat = catEntry.getKey();
            for (Map.Entry<String, Object> optEntry : catEntry.getValue().entrySet()) {
                String name = optEntry.getKey();
                Object value = optEntry.getValue();
                if (value instanceof Long) {
                    player.setOption(cat, name, (Long) value);
                } else if (value instanceof String) {
                    player.setOption(cat, name, (String) value);
                }
            }
        }
    }

    private void applyDataSource(IjkMediaPlayer player, Context context, Uri uri, boolean openAsset) throws IOException {
        if (openAsset && context != null) {
            AssetManager assetManager = context.getAssets();
            InputStream is = assetManager.open(uri.getPath() != null ? uri.getPath() : "", AssetManager.ACCESS_RANDOM);
            player.setDataSource(new RawMediaDataSource(is));
        } else if (context != null) {
            if (TextUtils.isEmpty(uri.getScheme()) || "file".equals(uri.getScheme())) {
                String path = uri.getPath() != null ? uri.getPath() : "";
                IMediaDataSource dataSource = new FileMediaDataSource(new File(path));
                player.setDataSource(dataSource);
            } else {
                player.setDataSource(context, uri);
            }
        }
    }

    private void applyOptions(Object options) {
        if (options instanceof Map) {
            final Map optionsMap = (Map) options;
            final Map<Integer, Map<String, Object>> nativeBatch = new HashMap<>();
            for (Object o : optionsMap.keySet()) {
                Object option = optionsMap.get(o);
                if (o instanceof Integer && option instanceof Map) {
                    int cat = (Integer) o;
                    Map optionMap = (Map) option;
                    for (Object key : optionMap.keySet()) {
                        Object value = optionMap.get(key);
                        if (key instanceof String && cat != 0) {
                            String name = (String) key;
                            if (value instanceof Number) {
                                nativeBatch.computeIfAbsent(cat, k -> new HashMap<>()).put(name, ((Number) value).longValue());
                            } else if (value instanceof String) {
                                nativeBatch.computeIfAbsent(cat, k -> new HashMap<>()).put(name, value);
                            }
                        } else if (key instanceof String) {
                            // cat == 0, hostCategory
                            String name = (String) key;
                            if (value instanceof Number) {
                                mHostOptions.addIntOption(name, ((Number) value).intValue());
                            } else if (value instanceof String) {
                                mHostOptions.addStrOption(name, (String) value);
                            }
                        }
                    }
                }
            }
            if (!nativeBatch.isEmpty() && mNativeExecutor != null && !mReleased) {
                final IjkMediaPlayer player = mIjkMediaPlayer;
                mNativeExecutor.execute(() -> {
                    if (mReleased || player == null) {
                        return;
                    }
                    for (Map.Entry<Integer, Map<String, Object>> catEntry : nativeBatch.entrySet()) {
                        int cat = catEntry.getKey();
                        for (Map.Entry<String, Object> optEntry : catEntry.getValue().entrySet()) {
                            String name = optEntry.getKey();
                            Object value = optEntry.getValue();
                            recordNativeOption(cat, name, value);
                            if (value instanceof Long) {
                                player.setOption(cat, name, (Long) value);
                            } else if (value instanceof String) {
                                player.setOption(cat, name, (String) value);
                            }
                        }
                    }
                });
            }
        }
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if (mReleased) {
            result.success(null);
            return;
        }
        //noinspection IfCanBeSwitch
        if (call.method.equals("setupSurface")) {
            long viewId = setupSurface();
            result.success(viewId);
        } else if (call.method.equals("setOption")) {
            final Integer category = call.argument("cat");
            final String key = call.argument("key");
            if (call.hasArgument("long")) {
                final Number value = call.argument("long");
                if (category != null && category != 0) {
                    final long longVal = value != null ? value.longValue() : 0L;
                    final IjkMediaPlayer player = mIjkMediaPlayer;
                    mNativeExecutor.execute(() -> {
                        if (mReleased || player == null) {
                            mMainHandler.post(() -> result.success(null));
                            return;
                        }
                        try {
                            recordNativeOption(category, key, longVal);
                            player.setOption(category, key, longVal);
                        } catch (Throwable t) {
                            Log.w("FIJKPLAYER", "setOption long error", t);
                        }
                        mMainHandler.post(() -> result.success(null));
                    });
                    return;
                } else if (category != null) {
                    // cat == 0, hostCategory
                    mHostOptions.addIntOption(key, value != null ? value.intValue() : 0);
                }
            } else if (call.hasArgument("str")) {
                final String value = call.argument("str");
                if (category != null && category != 0) {
                    final IjkMediaPlayer player = mIjkMediaPlayer;
                    mNativeExecutor.execute(() -> {
                        if (mReleased || player == null) {
                            mMainHandler.post(() -> result.success(null));
                            return;
                        }
                        try {
                            recordNativeOption(category, key, value);
                            player.setOption(category, key, value);
                        } catch (Throwable t) {
                            Log.w("FIJKPLAYER", "setOption str error", t);
                        }
                        mMainHandler.post(() -> result.success(null));
                    });
                    return;
                } else if (category != null) {
                    // cat == 0, hostCategory
                    mHostOptions.addStrOption(key, value);
                }
            } else {
                Log.w("FIJKPLAYER", "error arguments for setOptions");
            }
            result.success(null);
        } else if (call.method.equals("applyOptions")) {
            applyOptions(call.arguments);
            result.success(null);
        } else if (call.method.equals("setDataSource")) {
            String url = call.argument("url");
            Uri parsedUri = Uri.parse(url);
            boolean openAsset = false;
            if ("asset".equals(parsedUri.getScheme())) {
                openAsset = true;
                String host = parsedUri.getHost();
                String path = parsedUri.getPath() != null ? parsedUri.getPath().substring(1) : "";
                String asset = mEngine.lookupKeyForAsset(path, host);
                if (!TextUtils.isEmpty(asset)) {
                    parsedUri = Uri.parse(asset);
                }
            }
            final Uri uri = parsedUri;
            final boolean isAsset = openAsset;
            final Context context = mEngine.context();
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                if (mReleased || player == null) {
                    mMainHandler.post(() -> result.success(null));
                    return;
                }
                try {
                    if (context != null) {
                        try {
                            applyDataSource(player, context, uri, isAsset);
                        } catch (IllegalStateException firstError) {
                            // A late FFP_MSG_ERROR from an interrupted stream can land right after ijkmp_reset().
                            Log.w("FIJKPLAYER", "setDataSource hit IllegalStateException, resetting and retrying once", firstError);
                            player.reset();
                            applyRequiredPlayerOptions();
                            reapplyNativeOptions(player);
                            applyDataSource(player, context, uri, isAsset);
                        }
                    } else {
                        Log.e("FIJKPLAYER", "context null, can't setDataSource");
                    }
                    mIgnoringEvents = false;
                    mMainHandler.post(() -> {
                        if (!mReleased) {
                            handleEvent(PLAYBACK_STATE_CHANGED, initialized, -1, null);
                            if (context == null) {
                                handleEvent(PLAYBACK_STATE_CHANGED, error, -1, null);
                            }
                        }
                        result.success(null);
                    });
                } catch (FileNotFoundException e) {
                    mMainHandler.post(() -> result.error("-875574348", "Local File not found:" + e.getMessage(), null));
                } catch (IOException e) {
                    mMainHandler.post(() -> result.error("-1162824012", "Local IOException:" + e.getMessage(), null));
                } catch (IllegalStateException e) {
                    mMainHandler.post(() -> result.error("-10000", "IllegalStateException:" + e.getMessage(), null));
                }
            });
        } else if (call.method.equals("prepareAsync")) {
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                if (mReleased || player == null) {
                    mMainHandler.post(() -> result.success(null));
                    return;
                }
                mMainHandler.post(() -> {
                    if (!mReleased) {
                        handleEvent(PLAYBACK_STATE_CHANGED, asyncPreparing, -1, null);
                    }
                });
                try {
                    player.prepareAsync();
                    mMainHandler.post(() -> result.success(null));
                } catch (IllegalStateException e) {
                    Log.w("FIJKPLAYER", "prepareAsync error", e);
                    mMainHandler.post(() -> result.error("-10000", "IllegalStateException:" + e.getMessage(), null));
                }
            });
        } else if (call.method.equals("start")) {
            final Number resumePosition = call.argument("resumePosition");
            final boolean shouldSeek = resumePosition != null && resumePosition.longValue() > 0 && mState == paused;
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                if (mReleased || player == null) {
                    mMainHandler.post(() -> result.success(null));
                    return;
                }
                try {
                    if (shouldSeek) {
                        Log.i("FIJKPLAYER", "resume from position " + resumePosition.longValue());
                        player.seekTo(resumePosition.longValue());
                    }
                    player.start();
                    mMainHandler.post(() -> result.success(null));
                } catch (IllegalStateException e) {
                    Log.w("FIJKPLAYER", "start error", e);
                    mMainHandler.post(() -> result.error("-10000", "IllegalStateException:" + e.getMessage(), null));
                }
            });
        } else if (call.method.equals("pause")) {
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                if (mReleased || player == null) {
                    mMainHandler.post(() -> result.success(null));
                    return;
                }
                try {
                    player.pause();
                    mMainHandler.post(() -> result.success(null));
                } catch (IllegalStateException e) {
                    Log.w("FIJKPLAYER", "pause error", e);
                    mMainHandler.post(() -> result.error("-10000", "IllegalStateException:" + e.getMessage(), null));
                }
            });
        } else if (call.method.equals("stop")) {
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                try {
                    if (player != null) {
                        player.stop();
                    }
                } catch (Throwable t) {
                    Log.w("FIJKPLAYER", "player stop error", t);
                } finally {
                    mMainHandler.post(() -> {
                        if (!mReleased) {
                            handleEvent(PLAYBACK_STATE_CHANGED, stopped, -1, null);
                        }
                        result.success(null);
                    });
                }
            });
        } else if (call.method.equals("reset")) {
            mIgnoringEvents = true;
            final IjkMediaPlayer player = mIjkMediaPlayer;
            mNativeExecutor.execute(() -> {
                try {
                    mNativeOptions.clear();
                    if (player != null) {
                        player.reset();
                        applyRequiredPlayerOptions();
                    }
                } catch (Throwable t) {
                    Log.w("FIJKPLAYER", "player reset error", t);
                } finally {
                    mMainHandler.post(() -> {
                        if (!mReleased) {
                            handleEvent(PLAYBACK_STATE_CHANGED, idle, -1, null);
                        }
                        result.success(null);
                    });
                }
            });
        } else if (call.method.equals("getCurrentPosition")) {
            long pos = mIjkMediaPlayer.getCurrentPosition();
            result.success(pos);
        } else if (call.method.equals("setVolume")) {
            final Double volume = call.argument("volume");
            float vol = volume != null ? volume.floatValue() : 1.0f;
            mIjkMediaPlayer.setVolume(vol, vol);
            result.success(null);
        } else if (call.method.equals("seekTo")) {
            final Integer msec = call.argument("msec");
            if (mState == completed)
                handleEvent(PLAYBACK_STATE_CHANGED, paused, -1, null);
            mIjkMediaPlayer.seekTo(msec != null ? msec.longValue() : 0);
            result.success(null);
        } else if (call.method.equals("setLoop")) {
            final Integer loopCount = call.argument("loop");
            mIjkMediaPlayer.setLoopCount(loopCount != null ? loopCount : 1);
            result.success(null);
        } else if (call.method.equals("setSpeed")) {
            final Double speed = call.argument("speed");
            mIjkMediaPlayer.setSpeed(speed != null ? speed.floatValue() : 1.0f);
            result.success(null);
        } else if (call.method.equals("snapshot")) {
            mMethodChannel.invokeMethod("_onSnapshot", "not support");
            result.success(null);
        } else {
            result.notImplemented();
        }
    }
}
