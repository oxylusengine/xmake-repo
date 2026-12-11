package("vir")
    set_homepage("https://github.com/oxylusengine/vir")
    set_description("Vulkan Intermediate Representation, a render graph for modern Vulkan")
    set_license("MIT")

    add_urls("https://github.com/oxylusengine/vir.git")

    add_versions("2026.10.19", "cd4949b2fed17a0d2578ed8b1e2407438af9ca41")
    add_versions("2026.11.05", "7292281daa9c313a96da29a195a9e03f9250f020")
    add_versions("2026.11.26", "8bbecb9b6f8c4ea827b6cdb7488bdfea0ce792fe")
    add_versions("2026.11.26.1", "3af4d044eb9b9acd276596f5ab8f3777827b102a")
    add_versions("2026.11.26.2", "098a9f35e1ba598cfdb3332168601df671379712")
    add_versions("2026.11.26.3", "d71813dc5bd108ceca3973d691b5081c0f941b2f")
    add_versions("2026.12.01", "23e8591629ea65a172661b0f326306629209a203")
    add_versions("2026.12.01.1", "d46205c76611ab4a9da86159b3ed4f6e39b8183c")
    add_versions("2026.12.10", "af45bb2418f1276f1e27bad27ba02cbf5f224209")
    add_versions("2026.12.10.1", "7a4424297d5d13ceb06130138370900bdc2c08e5")

    -- a config, so the install hash follows it. tracy's own configs are not part of vir's hash, and a vir built
    -- with zones links only against an enabled tracy
    add_configs("profile", {description = "Enable Tracy profiling", default = false, type = "boolean"})

    add_deps("vulkan-headers", "vulkan-memory-allocator", "fmt", "unordered_dense", "svector")

    on_load(function (package)
        package:add("deps", "tracy", {configs = {tracy_enable = package:config("profile")}})
    end)

    on_install("windows|x64", "macosx|x86_64", "macosx|arm64", "linux|x86_64", "linux|arm64", "android|arm64-v8a", "android|x86_64", function (package)
        import("package.tools.xmake").install(package, {tests = false, profile = package:config("profile")})
    end)

    on_test(function (package)
        assert(os.isfile(path.join(package:installdir("include"), "vir", "Module.hpp")))
    end)
package_end()
