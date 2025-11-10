using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450

#--------------------------------------------------------------------------------------
# Helper Function Definition
#--------------------------------------------------------------------------------------

"""
Adds a new range of Unicode codepoints to an existing font object.
This function unloads the old font and reloads a new one with the combined
codepoint list. It modifies the font object passed via the `font_ref`.
"""
function AddCodepointRange!(font_ref::Ref{Font}, fontPath::String, start_cp::Int, stop_cp::Int)
    font = font_ref[] # Get the current Font object from the reference

    # 1. Get the list of codepoints already present in the font
    current_codepoints = Vector{Cint}(undef, font.glyphCount)
    for i in 1:font.glyphCount
        # Access the glyph data from the C pointer
        glyph = unsafe_load(font.glyphs, i)
        current_codepoints[i] = glyph.value
    end

    # 2. Create the new range of codepoints to be added
    new_range = Cint.(collect(start_cp:stop_cp))

    # 3. Combine the old and new codepoint lists
    updated_codepoints = vcat(current_codepoints, new_range)

    # 4. Unload the old font to free its resources
    UnloadFont(font)

    # 5. Load a new font using the expanded list of codepoints
    # The font size (32) is chosen to match the original C example's implicit size.
    new_font = LoadFontEx(fontPath, 32, updated_codepoints, length(updated_codepoints))
    
    # 6. Update the original font variable in the caller's scope via the reference
    font_ref[] = new_font
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - unicode ranges")

    font_path = joinpath(dirname(@__FILE__), "resources", "NotoSansTC-Regular.ttf")

    # Load font with default Unicode range: Basic ASCII [32-127]
    initial_font = LoadFont(font_path)
    if !IsFontValid(initial_font)
        println("ERROR: Could not load font file at ", font_path)
        CloseWindow()
        return
    end
    SetTextureFilter(initial_font.texture, TEXTURE_FILTER_BILINEAR)

    # Use a Ref to allow the font object to be replaced by the helper function
    font_ref = Ref(initial_font)

    unicodeRange = 0
    prevUnicodeRange = 0

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        if unicodeRange != prevUnicodeRange
            # Unload the existing font
            UnloadFont(font_ref[])

            # Load the base font again with just the default ASCII range
            font_ref[] = LoadFont(font_path)
            
            # This structure mimics the fall-through behavior of the C switch statement.
            # Pressing [4] will load ranges for 1, 2, 3, and 4.
            if unicodeRange >= 1 # European Languages
                AddCodepointRange!(font_ref, font_path, 0xc0, 0x17f)
                AddCodepointRange!(font_ref, font_path, 0x180, 0x24f)
            end
            if unicodeRange >= 2 # Greek
                AddCodepointRange!(font_ref, font_path, 0x370, 0x3ff)
                AddCodepointRange!(font_ref, font_path, 0x1f00, 0x1fff)
            end
            if unicodeRange >= 3 # Cyrillic
                AddCodepointRange!(font_ref, font_path, 0x400, 0x4ff)
                AddCodepointRange!(font_ref, font_path, 0x500, 0x52f)
                AddCodepointRange!(font_ref, font_path, 0x2de0, 0x2Dff)
                AddCodepointRange!(font_ref, font_path, 0xa640, 0xA69f)
            end
            if unicodeRange >= 4 # CJK (Japanese and Chinese)
                # WARNING: This is slow and memory-intensive!
                AddCodepointRange!(font_ref, font_path, 0x4e00, 0x9fff)
                AddCodepointRange!(font_ref, font_path, 0x3040, 0x309f) # Hiragana
                AddCodepointRange!(font_ref, font_path, 0x30A0, 0x30ff) # Katakana
                AddCodepointRange!(font_ref, font_path, 0xff00, 0xffef) # Full-width forms
            end

            prevUnicodeRange = unicodeRange
            SetTextureFilter(font_ref[].texture, TEXTURE_FILTER_BILINEAR)
        end

        # User input to change the loaded Unicode range
        if IsKeyPressed(KEY_ZERO) unicodeRange = 0
        elseif IsKeyPressed(KEY_ONE) unicodeRange = 1
        elseif IsKeyPressed(KEY_TWO) unicodeRange = 2
        elseif IsKeyPressed(KEY_THREE) unicodeRange = 3
        elseif IsKeyPressed(KEY_FOUR) unicodeRange = 4
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)
            
            let font = font_ref[] # Use a local variable for easier access
                DrawText("ADD CODEPOINTS: [1-Euro][2-Greek][3-Cyrillic][4-CJK]", 20, 20, 20, MAROON)
                
                # Render test strings
                DrawTextEx(font, "> English: Hello World!", Vector2(50, 70), 32, 1, DARKGRAY)
                DrawTextEx(font, "> Español: ¡Hola mundo!", Vector2(50, 120), 32, 1, DARKGRAY)
                DrawTextEx(font, "> Ελληνικά: Γειά σου κόσμε!", Vector2(50, 170), 32, 1, DARKGRAY)
                DrawTextEx(font, "> Русский: Привет мир!", Vector2(50, 220), 32, 0, DARKGRAY)
                DrawTextEx(font, "> 中文: 你好世界!", Vector2(50, 270), 32, 1, DARKGRAY)
                DrawTextEx(font, "> 日本語: こんにちは世界!", Vector2(50, 320), 32, 1, DARKGRAY)

                # Draw font texture atlas for visualization
                atlasScale = 380.0f0 / font.texture.width
                atlas_dest_rect = Rectangle(400.0f0, 16.0f0, font.texture.width * atlasScale, font.texture.height * atlasScale)
                
                DrawRectangleRec(atlas_dest_rect, BLACK)
                DrawTexturePro(font.texture, Rectangle(0, 0, font.texture.width, font.texture.height), atlas_dest_rect, Vector2(0, 0), 0.0f0, WHITE)
                DrawRectangleLines(400, 16, 380, 380, RED)

                DrawText(@sprintf("ATLAS SIZE: %ix%i px (x%.2f)", font.texture.width, font.texture.height, atlasScale), 20, 380, 20, BLUE)
                DrawText(@sprintf("CODEPOINTS GLYPHS LOADED: %i", font.glyphCount), 20, 410, 20, LIME)
            end

            DrawText("Font: Noto Sans TC. License: SIL Open Font License 1.1", SCREEN_WIDTH - 300, SCREEN_HEIGHT - 20, 10, GRAY)

            # Show a loading message if the range has changed this frame
            if prevUnicodeRange != unicodeRange
                DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, Fade(WHITE, 0.8f0))
                DrawRectangle(0, 125, SCREEN_WIDTH, 200, GRAY)
                DrawText("GENERATING FONT ATLAS...", 120, 210, 40, BLACK)
            end
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadFont(font_ref[])
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()