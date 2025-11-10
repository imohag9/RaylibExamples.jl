module KoalaSeasons 
    
#include("../../src/RaylibWrapper.jl")
using RaylibWrapper

# --- Include all project files ---
include("game.jl")
include("utils.jl")
include("atlas.jl")

include("collectibles.jl")
include("enemies.jl")
include("hazards.jl")
include("particles.jl")

# Screen modules
include("screens/logo.jl")
include("screens/title.jl")
include("screens/gameplay.jl")
include("screens/ending.jl")

# --- Asset Paths ---
const ASSETS_PATH = joinpath(@__DIR__, "assets")

function load_assets!(game::Game)
    # Load assets used across multiple screens
    game.font = LoadFont(joinpath(ASSETS_PATH, "graphics", "mainfont.png"))
    
    game.atlas01 = LoadTexture(joinpath(ASSETS_PATH, "graphics", "atlas01.png"))
    game.atlas02 = LoadTexture(joinpath(ASSETS_PATH, "graphics", "atlas02.png"))
    
    # Platform-specific shader loading
    shader_path = if get(ENV, "PLATFORM", "") == "WEB"
        joinpath(ASSETS_PATH, "shaders", "glsl100", "blend_color.fs")
    else
        joinpath(ASSETS_PATH, "shaders", "glsl330", "blend_color.fs")
    end
        @show "works"
    game.colorBlend = LoadShader(C_NULL, shader_path)
    @show "works"
    # Load sounds
    game.fxJump = LoadSound(joinpath(ASSETS_PATH, "audio", "jump.ogg"))
    @show "load sound works"

    game.fxDash = LoadSound(joinpath(ASSETS_PATH, "audio", "dash.ogg"))
    game.fxEatLeaves = LoadSound(joinpath(ASSETS_PATH, "audio", "eat_leaves.ogg"))
    game.fxHitResin = LoadSound(joinpath(ASSETS_PATH, "audio", "resin_hit.ogg"))
    game.fxWind = LoadSound(joinpath(ASSETS_PATH, "audio", "wind_sound.ogg"))
    game.fxDieSnake = LoadSound(joinpath(ASSETS_PATH, "audio", "snake_die.ogg"))
    game.fxDieDingo = LoadSound(joinpath(ASSETS_PATH, "audio", "dingo_die.ogg"))
    game.fxDieOwl = LoadSound(joinpath(ASSETS_PATH, "audio", "owl_die.ogg"))

    # Load music
    game.music = LoadMusicStream(joinpath(ASSETS_PATH, "audio", "jngl.xm"))
end

function unload_assets(game::Game)
    # Unload all assets in reverse order of loading
    UnloadMusicStream(game.music)
    UnloadSound(game.fxJump); UnloadSound(game.fxDash); UnloadSound(game.fxEatLeaves)
    UnloadSound(game.fxHitResin); UnloadSound(game.fxWind); UnloadSound(game.fxDieSnake)
    UnloadSound(game.fxDieDingo); UnloadSound(game.fxDieOwl)
    UnloadShader(game.colorBlend)
    UnloadTexture(game.atlas01)
    UnloadTexture(game.atlas02)
    UnloadFont(game.font)
end

# --- Screen Transition Logic ---
function transition_to_screen(game::Game, screen::GameScreen)
    game.onTransition = true
    game.transFadeOut = false
    game.transToScreen = screen
end

function update_transition!(game::Game)
    if !game.transFadeOut
        game.transAlpha += 0.05
        if game.transAlpha >= 1.0
            game.transAlpha = 1.0
            game.currentScreen = game.transToScreen
            game.transFadeOut = true
        end
    else # Fading out
        game.transAlpha -= 0.05
        if game.transAlpha <= 0.0
            game.transAlpha = 0.0
            game.transFadeOut = false
            game.onTransition = false
        end
    end
end

function draw_transition(game::Game)
    DrawRectangle(0, 0, game.screenWidth, game.screenHeight, Fade(BLACK, game.transAlpha))
end

# --- Main Game Entry Point ---
function main()
    game = Game()

    InitWindow(game.screenWidth, game.screenHeight, "Koala Seasons - Julia Edition")
    InitAudioDevice()
    SetTargetFPS(60)

    load_assets!(game)
    PlayMusicStream(game.music)
    SetMusicVolume(game.music, 0.8)

    # Initialize screen-specific states
    logo_screen = init_logo_screen(game)
    title_screen = init_title_screen(game)
    ending_screen = init_ending_screen(game) # Dummy init

    while !WindowShouldClose()
        UpdateMusicStream(game.music)

        # --- Update Logic ---
        if game.onTransition
            update_transition!(game)
        else
            if game.currentScreen == LOGO
                update_logo_screen!(logo_screen)
                if finish_logo_screen(logo_screen)
                    transition_to_screen(game, TITLE)
                end
            elseif game.currentScreen == TITLE
                update_title_screen!(title_screen)
                finish_result = finish_title_screen(title_screen)
                if finish_result == 2 # 2 means play game
                    init_gameplay_screen!(game)
                    transition_to_screen(game, GAMEPLAY)
                end
            elseif game.currentScreen == GAMEPLAY
                update_gameplay_screen!(game)
                if finish_gameplay_screen(game) == 1
                    ending_screen = init_ending_screen(game)
                    transition_to_screen(game, ENDING)
                end
            elseif game.currentScreen == ENDING
                update_ending_screen!(ending_screen, game)
                if finish_ending_screen(ending_screen)
                    init_gameplay_screen!(game) # Reset for new game
                    transition_to_screen(game, GAMEPLAY)
                end
            end
        end

        # --- Drawing Logic ---
        BeginDrawing()
        ClearBackground(RAYWHITE)

        if game.currentScreen == LOGO
            draw_logo_screen(logo_screen, game)
        elseif game.currentScreen == TITLE
            draw_title_screen(title_screen, game)
        elseif game.currentScreen == GAMEPLAY
            draw_gameplay_screen(game)
        elseif game.currentScreen == ENDING
            draw_ending_screen(ending_screen, game)
        end

        if game.onTransition
            draw_transition(game)
        end

        DrawRectangle(game.screenWidth - 200, game.screenHeight - 50, 200, 40, Fade(WHITE, 0.6))
        DrawText("ALPHA VERSION", game.screenWidth - 180, game.screenHeight - 40, 20, DARKGRAY)

        EndDrawing()
    end

    unload_assets(game)
    CloseAudioDevice()
    CloseWindow()
end

# Run the game!
main()

end