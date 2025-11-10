using RaylibWrapper

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const MAX_FONTS = 8

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - sprite fonts")

    # NOTE: Textures (including sprite fonts) MUST be loaded after Window initialization.
    fonts = Vector{Font}(undef, MAX_FONTS)

    # Construct the base path to the resources
    sprite_font_dir = joinpath(dirname(@__FILE__), "resources", "sprite_fonts")

    # Load the 8 different sprite fonts
    fonts[1] = LoadFont(joinpath(sprite_font_dir, "alagard.png"))
    fonts[2] = LoadFont(joinpath(sprite_font_dir, "pixelplay.png"))
    fonts[3] = LoadFont(joinpath(sprite_font_dir, "mecha.png"))
    fonts[4] = LoadFont(joinpath(sprite_font_dir, "setback.png"))
    fonts[5] = LoadFont(joinpath(sprite_font_dir, "romulus.png"))
    fonts[6] = LoadFont(joinpath(sprite_font_dir, "pixantiqua.png"))
    fonts[7] = LoadFont(joinpath(sprite_font_dir, "alpha_beta.png"))
    fonts[8] = LoadFont(joinpath(sprite_font_dir, "jupiter_crash.png"))

    messages = [
        "ALAGARD FONT designed by Hewett Tsoi",
        "PIXELPLAY FONT designed by Aleksander Shevchuk",
        "MECHA FONT designed by Captain Falcon",
        "SETBACK FONT designed by Brian Kent (AEnigma)",
        "ROMULUS FONT designed by Hewett Tsoi",
        "PIXANTIQUA FONT designed by Gerhard Grossmann",
        "ALPHA_BETA FONT designed by Brian Kent (AEnigma)",
        "JUPITER_CRASH FONT designed by Brian Kent (AEnigma)"
    ]

    spacings = [2, 4, 8, 4, 3, 4, 4, 1]

    positions = Vector{Vector2}(undef, MAX_FONTS)

    # Calculate the position for each message to be centered on screen
    for i in 1:MAX_FONTS
        font_size = Cfloat(fonts[i].baseSize * 2.0)
        spacing = Cfloat(spacings[i])
        text_size = MeasureTextEx(fonts[i], messages[i], font_size, spacing)
        
        pos_x = SCREEN_WIDTH / 2.0f0 - text_size.x / 2.0f0
        pos_y = 60.0f0 + fonts[i].baseSize + 45.0f0 * (i - 1) # Adjusted for 1-based index
        
        positions[i] = Vector2(pos_x, pos_y)
    end

    # Apply small manual Y position corrections
    positions[4] = Vector2(positions[4].x, positions[4].y + 8)
    positions[5] = Vector2(positions[5].x, positions[5].y + 2)
    positions[8] = Vector2(positions[8].x, positions[8].y - 8)

    colors = [MAROON, ORANGE, DARKGREEN, DARKBLUE, DARKPURPLE, LIME, GOLD, RED]

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        # No update logic in this example
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            DrawText("free sprite fonts included with raylib", 220, 20, 20, DARKGRAY)
            DrawLine(220, 50, 600, 50, DARKGRAY)

            for i in 1:MAX_FONTS
                font_size = Cfloat(fonts[i].baseSize * 2.0)
                spacing = Cfloat(spacings[i])
                DrawTextEx(fonts[i], messages[i], positions[i], font_size, spacing, colors[i])
            end

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    # Unload all the loaded font resources
    for i in 1:MAX_FONTS
        UnloadFont(fonts[i])
    end

    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()