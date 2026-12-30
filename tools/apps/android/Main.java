package tech.ghostchat.remi;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.ContentValues;
import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageInfo;
import android.graphics.Color;
import android.graphics.Insets;
import android.media.AudioManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.SystemClock;
import android.provider.MediaStore;
import android.util.Base64;
import android.view.Gravity;
import android.view.InputDevice;
import android.view.KeyEvent;
import android.view.View;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

/** One window with the page of Remi Studio in it. The page lies in the app (assets/page) and is shown under an address of its own that no network ever sees,
    so that it may keep games, use modules and wasm. bridge.js is the other side of what is called Native here. Nothing but Android itself is needed. */
public class Main extends Activity {
    static final String HOST = "remi.localhost", HOME = "https://" + HOST + "/index.html";
    /** The page draws with color-mix, which the web engine of Android has had since this version (March 2023). */
    static final int ENGINE = 111;
    static final int FILE_IN = 1, FILE_OUT = 2, LONGEST = 200000;

    private FrameLayout ground;
    private WebView web;
    private boolean full, dark, gone;
    private long goneAt = -60000, backAt;
    private ValueCallback<Uri[]> asked;
    private File waiting;                                                   // a file that waits for the person to say where it goes: Android 9 and older

    @Override protected void onCreate(Bundle kept) {
        super.onCreate(kept);
        setVolumeControlStream(AudioManager.STREAM_MUSIC);
        dark = (getResources().getConfiguration().uiMode & 0x30) == 0x20;
        ground = new FrameLayout(this);
        ground.setOnApplyWindowInsetsListener((v, in) -> room(in));
        setContentView(ground);
        if (Build.VERSION.SDK_INT >= 28) {
            WindowManager.LayoutParams how = getWindow().getAttributes();
            how.layoutInDisplayCutoutMode = Build.VERSION.SDK_INT >= 30 ? WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS : WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            getWindow().setAttributes(how);
        }
        if (Build.VERSION.SDK_INT >= 29) getWindow().setNavigationBarContrastEnforced(false);
        bars();
        for (File old : getCacheDir().listFiles((d, n) -> n.startsWith("out-"))) old.delete();
        begin(false);
    }

    /** Is there a web engine, and is it new enough? If not, say so in plain words instead of showing an empty page. */
    private void begin(boolean anyway) {
        PackageInfo engine = WebView.getCurrentWebViewPackage();
        if (engine == null) { words("This phone has no web engine that Remi could draw with.\n\nIn the Play Store look for \"Android System WebView\", put it on or switch it on, then open Remi Studio again.", "com.google.android.webview", null, null); return; }
        int version = 0;
        try { version = Integer.parseInt(engine.versionName.split("\\.")[0]); } catch (RuntimeException e) { version = ENGINE; }      // a phone that counts in another way: let it try
        if (version < ENGINE && !anyway) {
            words("The web engine of this phone is too old for Remi: it is version " + version + ", and he needs " + ENGINE + " or newer.\n\nUpdate it in the Play Store. It costs nothing. Then open Remi Studio again. Your games stay.", engine.packageName, "Try it anyway", () -> begin(true));
            return;
        }
        show();
    }

    private void show() {
        ground.removeAllViews();
        try { web = new WebView(this); } catch (RuntimeException e) { web = null; words("The web engine of this phone did not start. It may be in the middle of an update.\n\nWait a minute, then open Remi Studio again.", null, "Try again", () -> begin(true)); return; }
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setUseWideViewPort(true);
        s.setTextZoom(Math.min(s.getTextZoom(), 130));                      // large letters of the phone count, as far as the page has room for them
        web.setBackgroundColor(getColor(R.color.ground));
        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        web.setRendererPriorityPolicy(WebView.RENDERER_PRIORITY_IMPORTANT, true);      // in the back the phone may have the memory
        web.addJavascriptInterface(new Native(), "RemiNative");
        web.setWebViewClient(new Page());
        web.setWebChromeClient(new Files());
        ground.addView(web, new FrameLayout.LayoutParams(-1, -1));
        web.loadUrl(HOME);
        web.requestFocus();
        if (gone) web.onPause();                                            // made anew while the app is in the back
    }

    private void words(String text, String update, String label, Runnable anyway) {
        ground.removeAllViews();
        int gap = Math.round(24 * getResources().getDisplayMetrics().density);
        LinearLayout list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        list.setGravity(Gravity.CENTER);
        list.setPadding(gap, gap, gap, gap);
        TextView t = new TextView(this);
        t.setText(text); t.setTextSize(18); t.setTextColor(getColor(R.color.ink)); t.setPadding(0, 0, 0, gap);
        list.addView(t);
        if (update != null) list.addView(button("Open the Play Store", () -> { if (!go("market://details?id=" + update)) go("https://play.google.com/store/apps/details?id=" + update); }));
        if (anyway != null) list.addView(button(label, anyway));
        ground.addView(list, new FrameLayout.LayoutParams(-1, -1));
    }
    private Button button(String text, Runnable does) { Button b = new Button(this); b.setText(text); b.setAllCaps(false); b.setOnClickListener(v -> does.run()); return b; }

    // --- the edges: notch, bars, keyboard -----------------------------------------------------------------------------------------------------

    /** While one plays, the page has the whole glass and knows of the notch itself. Otherwise it stands between the bars and above the keyboard. */
    @SuppressWarnings("deprecation")
    private WindowInsets room(WindowInsets in) {
        if (full) { ground.setPadding(0, 0, 0, 0); return in; }
        if (Build.VERSION.SDK_INT >= 30) {
            Insets i = in.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout() | WindowInsets.Type.ime());
            ground.setPadding(i.left, i.top, i.right, i.bottom);
            return WindowInsets.CONSUMED;
        }
        ground.setPadding(in.getSystemWindowInsetLeft(), in.getSystemWindowInsetTop(), in.getSystemWindowInsetRight(), in.getSystemWindowInsetBottom());
        WindowInsets none = in.consumeSystemWindowInsets();
        return Build.VERSION.SDK_INT >= 28 ? none.consumeDisplayCutout() : none;
    }

    @SuppressWarnings("deprecation")
    private void bars() {
        View glass = getWindow().getDecorView();
        if (Build.VERSION.SDK_INT >= 30) {
            getWindow().setDecorFitsSystemWindows(false);
            WindowInsetsController c = glass.getWindowInsetsController();
            if (c != null) {
                int light = WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS | WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS;
                c.setSystemBarsAppearance(dark ? 0 : light, light);
                c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
                if (full) c.hide(WindowInsets.Type.systemBars()); else c.show(WindowInsets.Type.systemBars());
            }
        } else {
            int how = View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION;
            if (!dark) how |= View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
            if (full) how |= View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY;
            glass.setSystemUiVisibility(how);
        }
        glass.requestApplyInsets();
    }
    private void fullNow(boolean on) {
        full = on;
        if (on) getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON); else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        bars();
    }
    @Override public void onWindowFocusChanged(boolean here) { super.onWindowFocusChanged(here); if (here && full) bars(); }

    // --- coming, going, back ------------------------------------------------------------------------------------------------------------------

    /** web.onPause() does not promise to stop the music, so the page is told first: it stops its sound and puts the game into its pause. */
    @Override protected void onPause() { gone = true; if (web != null) { away(true); web.onPause(); } super.onPause(); }
    @Override protected void onResume() { super.onResume(); gone = false; if (web != null) { web.onResume(); away(false); } }
    private void away(boolean is) { web.evaluateJavascript("window.remiAway && remiAway(" + is + ")", null); }
    @Override protected void onDestroy() { if (web != null) { ground.removeView(web); web.destroy(); web = null; } super.onDestroy(); }

    /** The page closes what is open. With nothing open the app goes to the back and stays as it is. A page that does not answer holds nobody: the second press counts. */
    @SuppressWarnings("deprecation")
    @Override public void onBackPressed() {
        long now = SystemClock.uptimeMillis();
        boolean mute = backAt != 0 && now - backAt < 4000;
        if (web == null || mute) { backAt = 0; moveTaskToBack(true); return; }
        backAt = now;
        web.evaluateJavascript("!!(window.remiBack && remiBack())", said -> { backAt = 0; if (!"true".equals(said)) moveTaskToBack(true); });
    }
    /** Android makes a "back" out of button B of a controller when the page did not want it. In a game B is a move. */
    @Override public boolean dispatchKeyEvent(KeyEvent e) {
        boolean pad = (e.getSource() & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD || (e.getSource() & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK;
        if (pad && e.getKeyCode() == KeyEvent.KEYCODE_BACK && (e.getFlags() & KeyEvent.FLAG_FALLBACK) != 0) return true;
        return super.dispatchKeyEvent(e);
    }

    /** Another app opens it: the browser, the mail. Only addresses of the web and of mail go out, and the shop for the web engine. */
    private boolean go(String address) {
        Uri to = Uri.parse(address);
        String way = String.valueOf(to.getScheme()).toLowerCase();
        if (!way.equals("https") && !way.equals("http") && !way.equals("mailto") && !way.equals("market")) return false;
        try { startActivity(new Intent(Intent.ACTION_VIEW, to).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)); return true; } catch (ActivityNotFoundException e) { return false; }
    }
    private void say(String text) { runOnUiThread(() -> Toast.makeText(this, text, Toast.LENGTH_LONG).show()); }

    // --- the page -----------------------------------------------------------------------------------------------------------------------------

    private static final Map<String, String> KINDS = new HashMap<>();
    static {
        String[] all = {"html", "text/html", "js", "text/javascript", "css", "text/css", "json", "application/json", "webmanifest", "application/manifest+json", "svg", "image/svg+xml", "png", "image/png", "webp", "image/webp", "mp4", "video/mp4",
            "jpg", "image/jpeg", "webp", "image/webp", "woff2", "font/woff2", "wasm", "application/wasm", "zip", "application/zip", "txt", "text/plain"};
        for (int i = 0; i < all.length; i += 2) KINDS.put(all[i], all[i + 1]);
    }
    private static String kind(String name) { String k = KINDS.get(name.substring(name.lastIndexOf('.') + 1).toLowerCase()); return k == null ? "application/octet-stream" : k; }

    private class Page extends WebViewClient {
        @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
            if (!HOST.equals(r.getUrl().getHost())) return null;            // there is no internet for this app: such a request ends here
            String name = r.getUrl().getPath();
            name = name == null || name.equals("/") ? "index.html" : name.substring(1);
            Map<String, String> more = Collections.singletonMap("Cache-Control", "no-store");
            try {
                InputStream in = getAssets().open("page/" + name);
                String kind = kind(name);
                return new WebResourceResponse(kind, kind.startsWith("text/") || kind.endsWith("json") ? "utf-8" : null, 200, "OK", more, in);
            } catch (IOException e) {
                return new WebResourceResponse("text/plain", "utf-8", 404, "Not here", more, new ByteArrayInputStream(new byte[0]));
            }
        }
        @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
            if (HOST.equals(r.getUrl().getHost())) return false;
            if (r.hasGesture()) go(r.getUrl().toString());
            return true;
        }
        /** The phone took the page's memory away. The games are kept: show it anew, but do not go round in circles. */
        @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail why) {
            if (v != web) return true;
            boolean again = SystemClock.uptimeMillis() - goneAt < 60000;
            goneAt = SystemClock.uptimeMillis();
            ground.removeView(web); web.destroy(); web = null;
            fullNow(false); setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED);
            if (again) words("The phone ran out of memory twice. Your games are kept.\n\nClose other apps, then try again.", null, "Try again", () -> begin(true)); else show();
            return true;
        }
    }

    // --- files in and out ---------------------------------------------------------------------------------------------------------------------

    private class Files extends WebChromeClient {
        @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> answer, FileChooserParams how) {
            if (asked != null) asked.onReceiveValue(null);
            asked = answer;
            boolean picture = how.getAcceptTypes() != null && how.getAcceptTypes().length > 0;
            for (String t : how.getAcceptTypes()) picture &= t.startsWith("image/");
            Intent pick = new Intent(picture ? Intent.ACTION_GET_CONTENT : Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType(picture ? "image/*" : "*/*");      // many phones do not know what a .json is
            try { startActivityForResult(pick, FILE_IN); } catch (ActivityNotFoundException e) { asked = null; say("This phone has no app to choose a file with."); return false; }
            return true;
        }
    }
    @Override protected void onActivityResult(int what, int code, Intent data) {
        Uri at = code == RESULT_OK && data != null ? data.getData() : null;
        if (what == FILE_IN && asked != null) { asked.onReceiveValue(at == null ? null : new Uri[] {at}); asked = null; }
        if (what == FILE_OUT && waiting != null) {
            File from = waiting; waiting = null;
            if (at == null) { from.delete(); return; }
            new Thread(() -> {
                try (InputStream in = new FileInputStream(from); OutputStream out = getContentResolver().openOutputStream(at)) {
                    byte[] some = new byte[65536];
                    for (int n; (n = in.read(some)) > 0; ) out.write(some, 0, n);
                    say("Saved.");
                } catch (IOException | RuntimeException e) { say("That could not be saved. Is the phone full?"); }
                from.delete();
            }).start();
        }
    }

    /** One file on its way out: into Downloads (Android 10 and newer), or into our own corner until the person says where it goes. */
    private class Out {
        String name; Uri at; File file; OutputStream to;
        Out(String wanted) throws IOException {
            name = wanted.replaceAll("[\\\\/:*?\"<>|\\x00-\\x1f]", "-").replaceAll("^\\.+", "");
            if (name.length() > 120) name = name.substring(name.length() - 120);
            if (name.isEmpty()) name = "remi";
            if (Build.VERSION.SDK_INT >= 29) {
                ContentValues v = new ContentValues();
                v.put(MediaStore.MediaColumns.DISPLAY_NAME, name);
                v.put(MediaStore.MediaColumns.MIME_TYPE, kind(name));
                v.put(MediaStore.MediaColumns.IS_PENDING, 1);
                at = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
                if (at == null) throw new IOException("no place in Downloads");
                to = getContentResolver().openOutputStream(at);
            } else { file = File.createTempFile("out-", ".part", getCacheDir()); to = new FileOutputStream(file); }
            if (to == null) throw new IOException("closed");
        }
        void done() throws IOException {
            to.close();
            if (at != null) {
                ContentValues v = new ContentValues();
                v.put(MediaStore.MediaColumns.IS_PENDING, 0);
                getContentResolver().update(at, v, null, null);
                say("In your Downloads: " + name);
            } else runOnUiThread(() -> {
                if (waiting != null) waiting.delete();
                waiting = file;
                try { startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType(kind(name)).putExtra(Intent.EXTRA_TITLE, name), FILE_OUT); }
                catch (ActivityNotFoundException e) { waiting = null; file.delete(); say("This phone has no app to save a file with."); }
            });
        }
        void drop() {
            try { to.close(); } catch (IOException e) { /* it goes away anyway */ }
            if (at != null) getContentResolver().delete(at, null, null); else file.delete();
        }
    }

    /** What bridge.js may call. These run beside the window, not in it. */
    public class Native {
        private final Map<String, Out> open = new HashMap<>();

        /** The next piece of a file. '' is good; anything else says what went wrong, and then the file is gone. */
        @JavascriptInterface public synchronized String piece(String id, String name, String base64, boolean last) {
            Out o = open.get(id);
            try {
                if (o == null) open.put(id, o = new Out(name));
                o.to.write(Base64.decode(base64, Base64.DEFAULT));
                if (last) { open.remove(id); o.done(); }
                return "";
            } catch (IOException | RuntimeException e) {
                open.remove(id);
                if (o != null) o.drop();
                say("That could not be saved. Is the phone full?");
                return "not saved: " + e.getMessage();
            }
        }
        @JavascriptInterface public synchronized void drop(String id) { Out o = open.remove(id); if (o != null) o.drop(); }
        @JavascriptInterface public boolean copy(String text) {
            if (text.length() > LONGEST) return false;
            runOnUiThread(() -> getSystemService(ClipboardManager.class).setPrimaryClip(ClipData.newPlainText("Remi Studio", text)));
            return true;
        }
        @JavascriptInterface public boolean share(String title, String text) {
            if (text.length() > LONGEST) return false;
            runOnUiThread(() -> startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_SUBJECT, title).putExtra(Intent.EXTRA_TEXT, text), null)));
            return true;
        }
        @JavascriptInterface public void open(String address) { runOnUiThread(() -> go(address)); }
        @JavascriptInterface public void full(boolean on) { runOnUiThread(() -> fullNow(on)); }
        @JavascriptInterface public void turn(String way) {
            runOnUiThread(() -> setRequestedOrientation(way.startsWith("landscape") ? ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE : way.startsWith("portrait") ? ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT : ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED));
        }
        @JavascriptInterface public void look(String colour, boolean isDark) {
            runOnUiThread(() -> { try { ground.setBackgroundColor(Color.parseColor(colour)); dark = isDark; bars(); } catch (IllegalArgumentException e) { /* no colour: it stays */ } });
        }
    }
}
