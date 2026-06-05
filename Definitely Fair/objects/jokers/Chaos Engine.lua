SMODS.Atlas{
    key = "chaos_engine",
    path = "chaos_engine.png",
    px = 71,
    py = 95
}

SMODS.Joker{
    key = "chaos_engine",

    atlas = "chaos_engine",

    pos = {x = 0, y = 0},

    rarity = 3,
    cost = 8,

    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = false,

    unlocked = true,
    discovered = true,

    config = {
        extra = {
            card_targets = 2,
            joker_targets = 1
        }
    },

    loc_txt = {
        name = "Chaos Engine",
        text = {
            "At end of round,",
            "randomly applies a",
            "{C:attention}Seal{}, {C:attention}Enhancement{},",
            "{C:dark_edition}Edition{}, or {C:red}Sticker{}",
            "from all loaded content",
            "to random cards and Jokers"
        }
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.card_targets,
                card.ability.extra.joker_targets
            }
        }
    end,

    check_for_unlock = function(self, args)
        unlock_card(self)
    end,

    calculate = function(self, card, context)

        if context.end_of_round
        and not context.blueprint
        and not context.repetition then

            --------------------------------------------------
            -- Build dynamic pools
            --------------------------------------------------

            local enhancement_pool = {}
            local seal_pool = {}
            local sticker_pool = {}

            for k,v in pairs(G.P_CENTERS) do

                if v.set == "Enhanced" then
                    enhancement_pool[#enhancement_pool + 1] = v
                end

                if v.set == "Seal" then
                    seal_pool[#seal_pool + 1] = v
                end

                if v.set == "Sticker" then
                    sticker_pool[#sticker_pool + 1] = v
                end
            end

            local edition_pool = {
                {foil = true},
                {holo = true},
                {polychrome = true},
                {negative = true}
            }

            --------------------------------------------------
            -- Apply to Playing Cards
            --------------------------------------------------

            for i = 1, card.ability.extra.card_targets do

                if #G.playing_cards > 0 then

                    local target =
                        pseudorandom_element(
                            G.playing_cards,
                            pseudoseed("ce_card_"..i)
                        )

                    local effect_type =
                        pseudorandom(
                            pseudoseed("ce_effect_"..i)
                        )

                    --------------------------------------------------
                    -- Seal
                    --------------------------------------------------

                    if effect_type < 0.25
                    and #seal_pool > 0 then

                        local seal =
                            pseudorandom_element(
                                seal_pool,
                                pseudoseed("ce_seal_"..i)
                            )

                        target:set_seal(seal.key)

                    --------------------------------------------------
                    -- Enhancement
                    --------------------------------------------------

                    elseif effect_type < 0.50
                    and #enhancement_pool > 0 then

                        local enhancement =
                            pseudorandom_element(
                                enhancement_pool,
                                pseudoseed("ce_enh_"..i)
                            )

                        target:set_ability(enhancement)

                    --------------------------------------------------
                    -- Edition
                    --------------------------------------------------

                    elseif effect_type < 0.75 then

                        target:set_edition(
                            copy_table(
                                pseudorandom_element(
                                    edition_pool,
                                    pseudoseed("ce_ed_"..i)
                                )
                            ),
                            true
                        )

                    --------------------------------------------------
                    -- Sticker
                    --------------------------------------------------

                    elseif #sticker_pool > 0 then

                        local sticker =
                            pseudorandom_element(
                                sticker_pool,
                                pseudoseed("ce_sticker_"..i)
                            )

                        if sticker.apply then
                            sticker:apply(target)
                        end
                    end
                end
            end

            --------------------------------------------------
            -- Apply to Jokers
            --------------------------------------------------

            local joker_candidates = {}

            for _,j in ipairs(G.jokers.cards) do
                if j ~= card then
                    joker_candidates[#joker_candidates + 1] = j
                end
            end

            for i = 1, math.min(
                card.ability.extra.joker_targets,
                #joker_candidates
            ) do

                local target =
                    pseudorandom_element(
                        joker_candidates,
                        pseudoseed("ce_joker_"..i)
                    )

                local effect_type =
                    pseudorandom(
                        pseudoseed("ce_joker_effect_"..i)
                    )

                --------------------------------------------------
                -- Edition
                --------------------------------------------------

                if effect_type < 0.5 then

                    target:set_edition(
                        copy_table(
                            pseudorandom_element(
                                edition_pool,
                                pseudoseed("ce_joker_ed_"..i)
                            )
                        ),
                        true
                    )

                --------------------------------------------------
                -- Sticker
                --------------------------------------------------

                elseif #sticker_pool > 0 then

                    local sticker =
                        pseudorandom_element(
                            sticker_pool,
                            pseudoseed("ce_joker_sticker_"..i)
                        )

                    if sticker.apply then
                        sticker:apply(target)
                    end
                end
            end

            return {
                message = "CHAOS!"
            }
        end
    end
}