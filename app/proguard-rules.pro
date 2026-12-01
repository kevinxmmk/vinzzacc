# ProGuard rules untuk VINZZBEATZ Studio.
# File ini dirujuk app/build.gradle (release) — sebelumnya file-nya
# tidak ada, jadi build release gagal.
# Aplikasi ini tidak memakai minify (minifyEnabled false), jadi isinya
# hanya aturan penjaga standar.

-keep class com.vinzzbeatz.studio.MainActivity$AndroidBridge { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
