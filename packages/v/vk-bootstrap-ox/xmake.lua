-- upstream's vk-bootstrap with android allowed, nothing else differs
package("vk-bootstrap-ox")
    set_homepage("https://github.com/charles-lunarg/vk-bootstrap")
    set_description("Vulkan Bootstrapping Iibrary.")
    set_license("MIT")

    add_urls("https://github.com/charles-lunarg/vk-bootstrap/archive/refs/tags/$(version).tar.gz",
             "https://github.com/charles-lunarg/vk-bootstrap.git")

    add_versions("v1.4.354", "b1997896c269861be029fe394fb783280fab0480acb1b90c0995e4e28f68b34a")

    add_deps("vulkan-headers")

    add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})

    if is_plat("linux") then
        add_syslinks("dl")
    end

    on_install("windows", "linux", "macosx", "android", function (package)
        local version = package:version()
        local language_version
        if not version or version:ge("1.3.270") then
            language_version = "cxx17"
        else
            language_version = "cxx14"
        end
        io.writefile("xmake.lua", [[
            add_rules("mode.debug", "mode.release")
            add_requires("vulkan-headers")
            target("vk-bootstrap")
                set_kind("static")
                ]] .. "set_languages(\"" .. language_version .. "\")" .. [[
                add_files("src/VkBootstrap.cpp")
                add_headerfiles("src/VkBootstrap.h")
                add_headerfiles("src/VkBootstrapDispatch.h")
                add_headerfiles("src/VkBootstrapFeatureChain.h")
                add_packages("vulkan-headers")
                if is_plat("linux") then
                    add_syslinks("dl")
                end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        local configs = {}
        local version = package:version()
        if not version or version:ge("1.3.270") then
            configs.languages = "cxx17"
        else
            configs.languages = "cxx14"
        end
        assert(package:check_cxxsnippets({test = [[
            vkb::InstanceBuilder builder;
            auto inst_ret = builder.set_app_name ("Example Vulkan Application")
                        .request_validation_layers ()
                        .use_default_debug_messenger ()
                        .build ();
        ]]}, {configs = configs, includes = "VkBootstrap.h"}))
    end)
