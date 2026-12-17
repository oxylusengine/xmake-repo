-- Downstream counterpart of the engine's own `ox.components`: runs the ecsgen shipped inside the oxylus package over a
-- C++ game's headers with OX_COMPONENT structs. A C# game doesn't need it, its components are [Component] structs.
--
--   add_rules("@oxylus/components", { headers = { { "src/Components.hpp", "bind_game_components" } } })
--
-- Each header is relative to the target's script dir and paired with the function its generated file defines in
-- namespace ox. Include "<Header>.gen.inl" after the header in one .cpp, and hand the function to the engine before the
-- first scene: `ox::Scene::add_component_module("Game", ox::bind_game_components)`.
rule("components")
    on_config(function (target)
        target:add("includedirs", path.join(target:autogendir(), "components"))
    end)

    before_build(function (target)
        import("core.project.depend")

        local oxylus_pkg = target:pkg("oxylus")
        if not oxylus_pkg then
            return
        end

        local ecsgen = path.join(oxylus_pkg:installdir(), "bin", is_host("windows") and "ecsgen.exe" or "ecsgen")
        assert(os.isfile(ecsgen), "@oxylus/components: ecsgen not found at " .. ecsgen .. ", reinstall the oxylus package")

        local outputs = {}
        for _, entry in ipairs(target:extraconf("rules", "@oxylus/components", "headers") or {}) do
            local header = path.absolute(path.join(target:scriptdir(), entry[1]))
            local output = path.join(target:autogendir(), "components", path.basename(header) .. ".gen.inl")
            assert(not outputs[output], "@oxylus/components: two headers named %s, their generated files would collide",
                entry[1])
            outputs[output] = true

            depend.on_changed(function ()
                os.vrunv(ecsgen, { header, entry[2], output })
            end, {
                dependfile = target:dependfile(output),
                files = { header, ecsgen },
                values = { entry[2] },
                changed = target:is_rebuilt() or not os.isfile(output),
            })
        end
    end)
