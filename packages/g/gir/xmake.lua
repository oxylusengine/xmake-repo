package("gir")
    set_homepage("https://github.com/exdal/gir")
    set_description("Graphics Intermediate Representation, a render graph recorded every frame")
    set_license("Apache-2.0")

    add_urls("https://github.com/exdal/gir.git")

    add_versions("2026.12.27", "857633412dbaab8efca1fb4dbaa28130715ccd27")
    add_versions("2026.12.27.1", "8ee930d5124cd2757c59c090ae59c7901785800d")

    add_deps("vulkan-headers")

    -- the webgpu driver is installed too, but needs an implementation of webgpu.h to link
    add_links("gir_vulkan", "gir")
    if is_plat("linux") then
        add_syslinks("pthread")
    end

    on_install("windows|x64", "macosx|x86_64", "macosx|arm64", "linux|x86_64", "linux|arm64", function (package)
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(os.isfile(path.join(package:installdir("include"), "gir", "vulkan.hpp")))
    end)
package_end()
