using RaylibWrapper
using Printf # For @sprintf macro, similar to C's sprintf

const OPT_WIDTH = 220       # Max width for the options container
const MARGIN_SIZE = 8       # Size for the margins
const COLOR_SIZE = 16       # Size of the color select buttons

#------------------------------------------------------------------------------------
# Helper Functions
#------------------------------------------------------------------------------------

"""
Draw part of a texture (defined by a rectangle) with rotation and scale tiled into a destination rectangle.
This is a Julia translation of the C function provided in the example.
"""
function DrawTextureTiled(texture::Texture2D, source::Rectangle, dest::Rectangle, origin::Vector2, rotation::Cfloat, scale::Cfloat, tint::Color)
    if texture.id <= 0 || scale <= 0.0f0
        return # Avoid infinite loops
    end
    if source.width == 0 || source.height == 0
        return
    end

    tileWidth = round(Int, source.width * scale)
    tileHeight = round(Int, source.height * scale)

    if dest.width < tileWidth && dest.height < tileHeight
        # Can fit only one tile (cropping it)
        cropped_source_w = (dest.width / tileWidth) * source.width
        cropped_source_h = (dest.height / tileHeight) * source.height
        DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, cropped_source_h),
                       Rectangle(dest.x, dest.y, dest.width, dest.height), origin, rotation, tint)

    elseif dest.width <= tileWidth
        # Tiled vertically (one column)
        dy = 0
        while dy + tileHeight < dest.height
            cropped_source_w = (dest.width / tileWidth) * source.width
            DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, source.height),
                           Rectangle(dest.x, dest.y + dy, dest.width, Cfloat(tileHeight)), origin, rotation, tint)
            dy += tileHeight
        end
        # Fit last tile
        if dy < dest.height
            cropped_source_w = (dest.width / tileWidth) * source.width
            cropped_source_h = ((dest.height - dy) / tileHeight) * source.height
            DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, cropped_source_h),
                           Rectangle(dest.x, dest.y + dy, dest.width, dest.height - dy), origin, rotation, tint)
        end

    elseif dest.height <= tileHeight
        # Tiled horizontally (one row)
        dx = 0
        while dx + tileWidth < dest.width
            cropped_source_h = (dest.height / tileHeight) * source.height
            DrawTexturePro(texture, Rectangle(source.x, source.y, source.width, cropped_source_h),
                           Rectangle(dest.x + dx, dest.y, Cfloat(tileWidth), dest.height), origin, rotation, tint)
            dx += tileWidth
        end
        # Fit last tile
        if dx < dest.width
            cropped_source_w = ((dest.width - dx) / tileWidth) * source.width
            cropped_source_h = (dest.height / tileHeight) * source.height
            DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, cropped_source_h),
                           Rectangle(dest.x + dx, dest.y, dest.width - dx, dest.height), origin, rotation, tint)
        end
    else
        # Tiled both horizontally and vertically (rows and columns)
        dx = 0
        while dx + tileWidth < dest.width
            dy = 0
            while dy + tileHeight < dest.height
                DrawTexturePro(texture, source, Rectangle(dest.x + dx, dest.y + dy, Cfloat(tileWidth), Cfloat(tileHeight)), origin, rotation, tint)
                dy += tileHeight
            end
            # Fit last tile in the column
            if dy < dest.height
                cropped_source_h = ((dest.height - dy) / tileHeight) * source.height
                DrawTexturePro(texture, Rectangle(source.x, source.y, source.width, cropped_source_h),
                               Rectangle(dest.x + dx, dest.y + dy, Cfloat(tileWidth), dest.height - dy), origin, rotation, tint)
            end
            dx += tileWidth
        end
        # Fit last column of tiles
        if dx < dest.width
            dy = 0
            while dy + tileHeight < dest.height
                cropped_source_w = ((dest.width - dx) / tileWidth) * source.width
                DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, source.height),
                               Rectangle(dest.x + dx, dest.y + dy, dest.width - dx, Cfloat(tileHeight)), origin, rotation, tint)
                dy += tileHeight
            end
            # Draw final tile in the bottom right corner
            if dy < dest.height
                cropped_source_w = ((dest.width - dx) / tileWidth) * source.width
                cropped_source_h = ((dest.height - dy) / tileHeight) * source.height
                DrawTexturePro(texture, Rectangle(source.x, source.y, cropped_source_w, cropped_source_h),
                               Rectangle(dest.x + dx, dest.y + dy, dest.width - dx, dest.height - dy), origin, rotation, tint)
            end
        end
    end
end
    const screenWidth = 800
    const screenHeight = 450

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    SetConfigFlags(FLAG_WINDOW_RESIZABLE) # Make the window resizable
    InitWindow(screenWidth, screenHeight, "raylib [textures] example - tiled drawing")

    # Use a robust path to the resources folder
    res_path = joinpath(dirname(@__FILE__), "resources", "patterns.png")
    texPattern = LoadTexture(res_path)
    SetTextureFilter(texPattern, TEXTURE_FILTER_TRILINEAR)

    # Coordinates for all patterns inside the texture
    recPattern = [
        Rectangle(3, 3, 66, 66),
        Rectangle(75, 3, 100, 100),
        Rectangle(3, 75, 66, 66),
        Rectangle(7, 156, 50, 50),
        Rectangle(85, 106, 90, 45),
        Rectangle(75, 154, 100, 60)
    ]

    # Setup colors
    colors = [BLACK, MAROON, ORANGE, BLUE, PURPLE, BEIGE, LIME, RED, DARKGRAY, SKYBLUE]
    MAX_COLORS = length(colors)
    colorRec = Vector{Rectangle}(undef, MAX_COLORS)

    # Calculate rectangle for each color
    x, y = 0, 0
    for i in 1:MAX_COLORS
        colorRec[i] = Rectangle(2.0f0 + MARGIN_SIZE + x,
                                22.0f0 + 256.0f0 + MARGIN_SIZE + y,
                                Cfloat(COLOR_SIZE * 2),
                                Cfloat(COLOR_SIZE))

        # Using i-1 to match C's 0-based index logic for the split point
        if (i-1) == (MAX_COLORS ÷ 2 - 1)
            x = 0
            y += COLOR_SIZE + MARGIN_SIZE
        else
            x += (COLOR_SIZE * 2 + MARGIN_SIZE)
        end
    end

    # Julia is 1-indexed, so active items start at 1
    activePattern = 1
    activeCol = 1
    scale = 1.0f0
    rotation = 0.0f0

    SetTargetFPS(60)
    #---------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        if IsMouseButtonPressed(MOUSE_BUTTON_LEFT)
            mouse = GetMousePosition()

            # Check pattern selection (1-based loop)
            for i in eachindex(recPattern)
                # Construct the on-screen rectangle for collision checking
                checkRec = Rectangle(2 + MARGIN_SIZE + recPattern[i].x,
                                     40 + MARGIN_SIZE + recPattern[i].y,
                                     recPattern[i].width, recPattern[i].height)
                if CheckCollisionPointRec(mouse, checkRec)
                    activePattern = i
                    break
                end
            end

            # Check color selection (1-based loop)
            for i in 1:MAX_COLORS
                if CheckCollisionPointRec(mouse, colorRec[i])
                    activeCol = i
                    break
                end
            end
        end

        # Handle keyboard input
        if IsKeyPressed(KEY_UP) scale += 0.25f0 end
        if IsKeyPressed(KEY_DOWN) scale -= 0.25f0 end
        scale = clamp(scale, 0.25f0, 10.0f0)

        if IsKeyPressed(KEY_LEFT) rotation -= 25.0f0 end
        if IsKeyPressed(KEY_RIGHT) rotation += 25.0f0 end
        if IsKeyPressed(KEY_SPACE)
            rotation = 0.0f0
            scale = 1.0f0
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            # Draw the tiled area
            dest = Rectangle(Cfloat(OPT_WIDTH + MARGIN_SIZE), Cfloat(MARGIN_SIZE),
                             GetScreenWidth() - OPT_WIDTH - 2.0f0 * MARGIN_SIZE,
                             GetScreenHeight() - 2.0f0 * MARGIN_SIZE)
            DrawTextureTiled(texPattern, recPattern[activePattern], dest,
                             Vector2(0.0f0, 0.0f0), rotation, scale, colors[activeCol])

            # Draw options panel
            DrawRectangle(MARGIN_SIZE, MARGIN_SIZE, OPT_WIDTH - MARGIN_SIZE, GetScreenHeight() - 2 * MARGIN_SIZE, Fade(LIGHTGRAY, 0.5f0))
            
            DrawText("Select Pattern", 2 + MARGIN_SIZE, 30 + MARGIN_SIZE, 10, BLACK)
            DrawTexture(texPattern, 2 + MARGIN_SIZE, 40 + MARGIN_SIZE, BLACK)
            DrawRectangle(2 + MARGIN_SIZE + round(Int, recPattern[activePattern].x),
                          40 + MARGIN_SIZE + round(Int, recPattern[activePattern].y),
                          round(Int, recPattern[activePattern].width),
                          round(Int, recPattern[activePattern].height), Fade(DARKBLUE, 0.3f0))

            DrawText("Select Color", 2 + MARGIN_SIZE, 10 + 256 + MARGIN_SIZE, 10, BLACK)
            for i in 1:MAX_COLORS
                DrawRectangleRec(colorRec[i], colors[i])
                if activeCol == i
                    DrawRectangleLinesEx(colorRec[i], 3, Fade(WHITE, 0.5f0))
                end
            end
            
            # Use @sprintf for formatted text, similar to C's TextFormat
            DrawText("Scale (UP/DOWN to change)", 2 + MARGIN_SIZE, 80 + 256 + MARGIN_SIZE, 10, BLACK)
            DrawText(@sprintf("%.2fx", scale), 2 + MARGIN_SIZE, 92 + 256 + MARGIN_SIZE, 20, BLACK)

            DrawText("Rotation (LEFT/RIGHT to change)", 2 + MARGIN_SIZE, 122 + 256 + MARGIN_SIZE, 10, BLACK)
            DrawText(@sprintf("%.0f degrees", rotation), 2 + MARGIN_SIZE, 134 + 256 + MARGIN_SIZE, 20, BLACK)

            DrawText("Press [SPACE] to reset", 2 + MARGIN_SIZE, 164 + 256 + MARGIN_SIZE, 10, DARKBLUE)

            DrawText("$(GetFPS()) FPS", 2 + MARGIN_SIZE, 2 + MARGIN_SIZE, 20, BLACK)
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadTexture(texPattern)
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()