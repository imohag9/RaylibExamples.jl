using RaylibWrapper
using Printf

# For desktop, Raylib typically uses GLSL 330
const GLSL_VERSION = 330

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    screenWidth = 800
    screenHeight = 450

    InitWindow(screenWidth, screenHeight, "raylib [shaders] example - texture outline")

    # Load the texture for the character
    texture_path = joinpath(dirname(@__FILE__), "resources", "fudesumi.png")

    texture = LoadTexture(texture_path)
    if !IsTextureValid(texture)
        println("ERROR: Could not load texture resources/fudesumi.png")
        CloseWindow()
        return
    end

    # Load the outline shader. The first argument `C_NULL` tells Raylib to use its default vertex shader.
    shader_path = joinpath(dirname(@__FILE__),"resources", "shaders", "glsl$(GLSL_VERSION)", "outline.fs")
    shdrOutline = LoadShader(C_NULL, shader_path)
    if !IsShaderValid(shdrOutline)
        println("ERROR: Could not load shader ", shader_path)
        UnloadTexture(texture)
        CloseWindow()
        return
    end

    # --- Shader Uniforms Setup ---
    # Define the variables that will be passed to the shader
    outlineSize = Ref(2.0f0) # Use a Ref to easily pass its memory address to the C function
    outlineColor = [1.0f0, 0.0f0, 0.0f0, 1.0f0]  # Normalized RED color (Vec4)
    textureSize = [Float32(texture.width), Float32(texture.height)] # (Vec2)

    # Get the memory locations of the uniform variables in the shader program
    outlineSizeLoc = GetShaderLocation(shdrOutline, "outlineSize")
    outlineColorLoc = GetShaderLocation(shdrOutline, "outlineColor")
    textureSizeLoc = GetShaderLocation(shdrOutline, "textureSize")

    # Set the initial values for the shader uniforms
    SetShaderValue(shdrOutline, outlineSizeLoc, outlineSize, SHADER_UNIFORM_FLOAT)
    SetShaderValue(shdrOutline, outlineColorLoc, outlineColor, SHADER_UNIFORM_VEC4)
    SetShaderValue(shdrOutline, textureSizeLoc, textureSize, SHADER_UNIFORM_VEC2)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        # Update outline size based on mouse wheel movement
        outlineSize[] += GetMouseWheelMove()
        if outlineSize[] < 1.0f0
            outlineSize[] = 1.0f0
        end

        # Send the updated outline size to the shader
        SetShaderValue(shdrOutline, outlineSizeLoc, outlineSize, SHADER_UNIFORM_FLOAT)
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()

            ClearBackground(RAYWHITE)

            # Begin using the custom shader
            BeginShaderMode(shdrOutline)

                # All drawing operations here will be processed by the shader
                DrawTexture(texture, div(screenWidth, 2) - div(texture.width, 2), -30, WHITE)

            # Stop using the custom shader
            EndShaderMode()

            # Draw UI text on top
            DrawText("Shader-based\ntexture\noutline", 10, 10, 20, GRAY)
            DrawText("Scroll mouse wheel to\nchange outline size", 10, 72, 20, GRAY)
            DrawText(@sprintf("Outline size: %i px", outlineSize[]), 10, 120, 20, MAROON)

            DrawFPS(710, 10)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadTexture(texture)
    UnloadShader(shdrOutline)

    CloseWindow()        # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()