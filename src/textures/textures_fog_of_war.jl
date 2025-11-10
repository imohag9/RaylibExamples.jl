using RaylibWrapper

const MAP_TILE_SIZE = 32         # Tiles size 32x32 pixels
const PLAYER_SIZE = 16           # Player size
const PLAYER_TILE_VISIBILITY = 2   # Player can see 2 tiles around its position

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
# Map data type
mutable struct Map
    tilesX::Cuint            # Number of tiles in X axis
    tilesY::Cuint            # Number of tiles in Y axis
    tileIds::Vector{Cuchar}  # Tile ids (tilesX*tilesY), defines type of tile
    tileFog::Vector{Cuchar}  # Tile fog state (0: full, 1: visible, 2: partial)
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    screenWidth = 800
    screenHeight = 450

    InitWindow(screenWidth, screenHeight, "raylib [textures] example - fog of war")

    # Initialize the map struct
    tilesX, tilesY = 25, 15
    # In Julia, we use vectors which are managed by the garbage collector.
    # `zeros` creates a pre-filled array, similar to `calloc`.
    tileIds = zeros(Cuchar, tilesX * tilesY)
    tileFog = zeros(Cuchar, tilesX * tilesY)
    map = Map(tilesX, tilesY, tileIds, tileFog)

    # Load map tiles (generating random tile ids for testing)
    # Julia arrays are 1-based, so the loop goes from 1 to the total number of tiles.
    for i in 1:(map.tilesY * map.tilesX)
        map.tileIds[i] = GetRandomValue(0, 1)
    end

    # Player position on the screen (pixel coordinates)
    playerPosition = Vector2(180, 130)
    playerTileX = 0
    playerTileY = 0

    # Render texture to render fog of war
    fogOfWar = LoadRenderTexture(map.tilesX, map.tilesY)
    SetTextureFilter(fogOfWar.texture, TEXTURE_FILTER_BILINEAR)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        # Move player around
        if IsKeyDown(KEY_RIGHT) playerPosition.x += 5 end
        if IsKeyDown(KEY_LEFT)  playerPosition.x -= 5 end
        if IsKeyDown(KEY_DOWN)  playerPosition.y += 5 end
        if IsKeyDown(KEY_UP)    playerPosition.y -= 5 end

        # Check player position to avoid moving outside tilemap limits
        mapWidth = map.tilesX * MAP_TILE_SIZE
        mapHeight = map.tilesY * MAP_TILE_SIZE
        playerPosition.x = clamp(playerPosition.x, 0, mapWidth - PLAYER_SIZE)
        playerPosition.y = clamp(playerPosition.y, 0, mapHeight - PLAYER_SIZE)

        # Previous visited tiles are set to partial fog
        # A fog state of 1 (visible) becomes 2 (partial fog).
        for i in 1:(map.tilesX * map.tilesY)
            if map.tileFog[i] == 1
                map.tileFog[i] = 2
            end
        end

        # Get current tile position from player pixel position
        playerTileX = floor(Int, (playerPosition.x + PLAYER_SIZE / 2) / MAP_TILE_SIZE)
        playerTileY = floor(Int, (playerPosition.y + PLAYER_SIZE / 2) / MAP_TILE_SIZE)

        # Check visibility and update fog around the player
        # The loop ranges are adjusted for Julia's syntax
        for y in (playerTileY - PLAYER_TILE_VISIBILITY):(playerTileY + PLAYER_TILE_VISIBILITY)
            for x in (playerTileX - PLAYER_TILE_VISIBILITY):(playerTileX + PLAYER_TILE_VISIBILITY)
                # Check tilemap limits to avoid out-of-bounds access
                if (x >= 0) && (x < map.tilesX) && (y >= 0) && (y < map.tilesY)
                    # Convert 2D tile coords to 1D array index (1-based)
                    index = y * map.tilesX + x + 1
                    map.tileFog[index] = 1 # Set tile to visible
                end
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        # Draw fog of war to a small render texture
        BeginTextureMode(fogOfWar)
            ClearBackground(BLANK)
            # Loop through all tiles (0-based for drawing coordinates)
            for y in 0:(map.tilesY - 1)
                for x in 0:(map.tilesX - 1)
                    index = y * map.tilesX + x + 1 # 1-based index for fog data
                    if map.tileFog[index] == 0 # Full fog
                        DrawRectangle(x, y, 1, 1, BLACK)
                    elseif map.tileFog[index] == 2 # Partial fog
                        DrawRectangle(x, y, 1, 1, Fade(BLACK, 0.8f0))
                    end
                end
            end
        EndTextureMode()

        BeginDrawing()
            ClearBackground(RAYWHITE)

            # Loop through all tiles (0-based for drawing coordinates)
            for y in 0:(map.tilesY - 1)
                for x in 0:(map.tilesX - 1)
                    index = y * map.tilesX + x + 1 # 1-based index for tile data
                    
                    # Draw tiles from id
                    tile_color = (map.tileIds[index] == 0) ? BLUE : Fade(BLUE, 0.9f0)
                    DrawRectangle(x * MAP_TILE_SIZE, y * MAP_TILE_SIZE, MAP_TILE_SIZE, MAP_TILE_SIZE, tile_color)
                    DrawRectangleLines(x * MAP_TILE_SIZE, y * MAP_TILE_SIZE, MAP_TILE_SIZE, MAP_TILE_SIZE, Fade(DARKBLUE, 0.5f0))
                end
            end

            # Draw player
            DrawRectangleV(playerPosition, Vector2(PLAYER_SIZE, PLAYER_SIZE), RED)

            # Draw fog of war texture (scaled to full map size)
            # The source rectangle's height is negative to flip the texture vertically
            srcRect = Rectangle(0, 0, Cfloat(fogOfWar.texture.width), -Cfloat(fogOfWar.texture.height))
            destRect = Rectangle(0, 0, Cfloat(map.tilesX * MAP_TILE_SIZE), Cfloat(map.tilesY * MAP_TILE_SIZE))
            origin = Vector2(0, 0)
            DrawTexturePro(fogOfWar.texture, srcRect, destRect, origin, 0.0f0, WHITE)

            # Draw UI text using Julia's string interpolation
            DrawText("Current tile: [$playerTileX, $playerTileY]", 10, 10, 20, RAYWHITE)
            DrawText("ARROW KEYS to move", 10, screenHeight - 25, 20, RAYWHITE)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    # No need to free map.tileIds or map.tileFog; Julia's garbage collector handles it.

    UnloadRenderTexture(fogOfWar)  # Unload render texture
    CloseWindow()                  # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()