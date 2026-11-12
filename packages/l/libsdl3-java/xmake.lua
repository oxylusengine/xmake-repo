-- SDL's Android Java glue (org.libsdl.app), which the libsdl3 package doesn't install. An APK compiles it next to
-- the game's activity, so its version has to match the libsdl3 the game links
package("libsdl3-java")
    set_kind("library", {headeronly = true})
    set_homepage("https://www.libsdl.org/")
    set_description("SDL3's Android Java sources")
    set_license("zlib")

    add_urls("https://www.libsdl.org/release/SDL3-$(version).zip",
             "https://github.com/libsdl-org/SDL/releases/download/release-$(version)/SDL3-$(version).zip")

    add_versions("3.4.12", "3d4de8967a49c0451e775a0c1e9022092c19fdef41ba38a83fcf031c5a6496e2")

    on_install(function (package)
        os.cp("android-project/app/src/main/java", package:installdir("share"))
    end)

    on_test(function (package)
        assert(os.isfile(path.join(package:installdir("share"), "java", "org", "libsdl", "app", "SDLActivity.java")))
    end)
package_end()
