SMODS.Atlas{
    key = "all_in_deck",
    path = "Image.png",
    px = 71,
    py = 95
}

SMODS.Back{
    key = "all_in_deck",
    atlas = "all_in_deck",
    pos = { x = 0, y = 0 },

    unlocked = true,
    discovered = true,

    config = {
        extra = {}
    },

    loc_txt = {
        name = "All In Deck",
        text = {
            "You have only {C:attention}1 hand{} per round",
            "You have {C:red}0 discards{}",
            "You may play {C:attention}any number of cards{}",
            "from your hand at once"
        }
    },

    -- Set up the run's starting rules
    apply = function(self, back)
        if G.GAME then
            G.GAME.starting_params = G.GAME.starting_params or {}
            G.GAME.starting_params.hands = 1
            G.GAME.starting_params.discards = 0
        end
    end,

    -- Re-enforce the rules each blind/round
    calculate = function(self, back, context)
        if context.setting_blind and not context.blueprint then
            if G.GAME then
                G.GAME.round_resets = G.GAME.round_resets or {}
                G.GAME.current_round = G.GAME.current_round or {}

                G.GAME.round_resets.hands = 1
                G.GAME.round_resets.discards = 0

                G.GAME.current_round.hands = 1
                G.GAME.current_round.hands_left = 1
                G.GAME.current_round.discards = 0
                G.GAME.current_round.discards_left = 0
            end

            if G.hand then
                G.hand.config.card_limit = 9999
            end

            return {
                message = "ALL IN!",
                colour = G.C.RED
            }
        end
    end
}