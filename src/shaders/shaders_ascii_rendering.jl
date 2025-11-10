using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const GLSL_VERSION = 330

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [shaders] example - ascii rendering")

    # --- Resource Loading ---
    resource_dir = joinpath(dirname(@__FILE__), "resources")
    fudesumi = LoadTexture(joinpath(resource_dir, "fudesumi.png"))
    raysan = LoadTexture(joinpath(resource_dir, "raysan.png"))
    if !IsTextureValid(fudesumi) || !IsTextureValid(raysan) return end

    shader_path = joinpath(resource_dir, "shaders", "glsl$(GLSL_VERSION)", "ascii.fs")
    shader = LoadShader(C_NULL, shader_path)
    if !IsShaderValid(shader) return end
    # --- End Resource Loading ---

    # Get shader uniform locations
    resolutionLoc = GetShaderLocation(shader, "resolution")
    fontSizeLoc = GetShaderLocation(shader, "fontSize")
    
    # Set the character size for the ASCII effect (must be 9.0 or more)
    fontSize = Ref(9.0f0)
    
    # Send initial resolution and font size to the shader
    resolution = [Float32(SCREEN_WIDTH), Float32(SCREEN_HEIGHT)]
    SetShaderValue(shader, resolutionLoc, resolution, SHADER_UNIFORM_VEC2)
    SetShaderValue(shader, fontSizeLoc, fontSize, SHADER_UNIFORM_FLOAT)

    circlePos = Vector2(40.0f0, SCREEN_HEIGHT * 0.5f0)
    circleSpeed = 1.0f0

    # Create a RenderTexture to draw the scene into before applying the shader
    target = LoadRenderTexture(SCREEN_WIDTH, SCREEN_HEIGHT)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        circlePos.x += circleSpeed
        if (circlePos.x > 200.0f0) || (circlePos.x < 40.0f0)
            circleSpeed *= -1.0f0 # Reverse speed
        end

        # Increase/decrease font size with arrow keys
        if IsKeyPressed(KEY_LEFT) && (fontSize[] > 9.0)
            fontSize[] -= 1.0f0
        end
        if IsKeyPressed(KEY_RIGHT) && (fontSize[] < 15.0)
            fontSize[] += 1.0f0
        end
        
        # Send updated font size to the shader
        SetShaderValue(shader, fontSizeLoc, fontSize, SHADER_UNIFORM_FLOAT)

        # Draw
        #----------------------------------------------------------------------------------
        # 1. Draw the entire scene to our off-screen render texture
        BeginTextureMode(target)
            ClearBackground(WHITE)
            DrawTexture(fudesumi, 500, -30, WHITE)
            DrawTextureV(raysan, circlePos, WHITE)
        EndTextureMode()
        
        # 2. Draw the result to the screen, applying the post-processing ASCII shader
        BeginDrawing()
            ClearBackground(RAYWHITE)

            BeginShaderMode(shader)
                # Draw the render texture to the screen. The shader will process every pixel.
                # The negative height in the source rectangle flips the texture vertically,
                # which is necessary because OpenGL renders textures upside down.
                source_rect = Rectangle(0, 0, target.texture.width, -target.texture.height)
                DrawTextureRec(target.texture, source_rect, Vector2(0, 0), WHITE)
            EndShaderMode()

            # Draw UI on top
            DrawRectangle(0, 0, SCREEN_WIDTH, 40, BLACK)
            DrawText(@sprintf("Ascii effect - FontSize: %.0f - [Left] -1 [Right] +1", fontSize[]), 120, 10, 20, LIGHTGRAY)
            DrawFPS(10, 10)
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadRenderTexture(target)
    UnloadShader(shader)
    UnloadTexture(fudesumi)
    UnloadTexture(raysan)
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()