using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const GLSL_VERSION = 330

const MAX_SPOTS = 3        # NOTE: Must match the #define in the shader
const MAX_STARS = 400

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
# Spot data
mutable struct Spot
    position::Vector2
    speed::Vector2
    inner::Cfloat
    radius::Cfloat

    # Shader uniform locations
    positionLoc::Cint
    innerLoc::Cint
    radiusLoc::Cint
end

# Stars in the star field have a position and velocity
mutable struct Star
    position::Vector2
    speed::Vector2
end

#--------------------------------------------------------------------------------------
# Module Functions Definition (Julia style)
#--------------------------------------------------------------------------------------
"Resets a star to the center with a new random velocity"
function ResetStar!(star::Star)
    star.position = Vector2(SCREEN_WIDTH / 2.0f0, SCREEN_HEIGHT / 2.0f0)
    
    star.speed = Vector2(0.0f0, 0.0f0)
    # Ensure the star has a minimum speed
    while (abs(star.speed.x) + abs(star.speed.y)) < 1.0f0
        star.speed.x = GetRandomValue(-1000, 1000) / 100.0f0
        star.speed.y = GetRandomValue(-1000, 1000) / 100.0f0
    end

    # Give the star a bit of a push to start
    star.position = Vector2Add(star.position, Vector2Scale(star.speed, 8.0f0))
end

"Updates a star's position and resets it if it goes off-screen"
function UpdateStar!(star::Star)
    star.position = Vector2Add(star.position, star.speed)

    if (star.position.x < 0) || (star.position.x > SCREEN_WIDTH) ||
       (star.position.y < 0) || (star.position.y > SCREEN_HEIGHT)
        ResetStar!(star)
    end
end


#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [shaders] example - spotlight")
    HideCursor()
    
    # --- Resource Loading ---
    resource_dir = joinpath(dirname(@__FILE__), "resources")
    texRay = LoadTexture(joinpath(resource_dir, "raysan.png"))
    if !IsTextureValid(texRay) return end

    shader_path = joinpath(resource_dir, "shaders", "glsl$(GLSL_VERSION)", "spotlight.fs")
    shdrSpot = LoadShader(C_NULL, shader_path)
    if !IsShaderValid(shdrSpot) return end
    # --- End Resource Loading ---
    
    stars = [Star(Vector2(0,0), Vector2(0,0)) for _ in 1:MAX_STARS]
    for i in 1:MAX_STARS ResetStar!(stars[i]) end

    # Progress all the stars on, so they don't all start in the centre
    for _ in 1:div(SCREEN_WIDTH, 2)
        for i in 1:MAX_STARS UpdateStar!(stars[i]) end
    end

    frameCounter = 0

    # Get the locations of spot uniforms in the shader
    spots = Vector{Spot}(undef, MAX_SPOTS)
    for i in 1:MAX_SPOTS
        # Shader expects array indices 0, 1, 2...
        c_index = i - 1 
        posName = "spots[$(c_index)].pos"
        innerName = "spots[$(c_index)].inner"
        radiusName = "spots[$(c_index)].radius"

        spots[i] = Spot(
            Vector2(0,0), Vector2(0,0), 0, 0,
            GetShaderLocation(shdrSpot, posName),
            GetShaderLocation(shdrSpot, innerName),
            GetShaderLocation(shdrSpot, radiusName)
        )
    end

    # Pass screenWidth to shader for the split-screen effect
    wLoc = GetShaderLocation(shdrSpot, "screenWidth")
    sw = Ref(Float32(SCREEN_WIDTH))
    SetShaderValue(shdrSpot, wLoc, sw, SHADER_UNIFORM_FLOAT)

    # Randomize the locations and velocities of the spotlights
    for i in 1:MAX_SPOTS
        spots[i].position = Vector2(GetRandomValue(64, SCREEN_WIDTH - 64), GetRandomValue(64, SCREEN_HEIGHT - 64))
        
        spots[i].speed = Vector2(0,0)
        while (abs(spots[i].speed.x) + abs(spots[i].speed.y)) < 2
            spots[i].speed.x = GetRandomValue(-400, 400) / 25.0f0
            spots[i].speed.y = GetRandomValue(-400, 400) / 25.0f0
        end

        spots[i].inner = 28.0f0 * i
        spots[i].radius = 48.0f0 * i

        SetShaderValue(shdrSpot, spots[i].positionLoc, Ref(spots[i].position), SHADER_UNIFORM_VEC2)
        SetShaderValue(shdrSpot, spots[i].innerLoc, Ref(spots[i].inner), SHADER_UNIFORM_FLOAT)
        SetShaderValue(shdrSpot, spots[i].radiusLoc, Ref(spots[i].radius), SHADER_UNIFORM_FLOAT)
    end

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        frameCounter += 1

        # Move the stars
        for i in 1:MAX_STARS UpdateStar!(stars[i]) end

        # Update the spots and send their new positions to the shader
        for i in 1:MAX_SPOTS
            if i == 1 # First spot follows the mouse
                mp = GetMousePosition()
                spots[i].position.x = mp.x
                spots[i].position.y = SCREEN_HEIGHT - mp.y # Y is inverted for the shader
            else # Other spots bounce around
                spots[i].position = Vector2Add(spots[i].position, spots[i].speed)

                if spots[i].position.x < 64 || spots[i].position.x > (SCREEN_WIDTH - 64)
                    spots[i].speed.x *= -1.0f0
                end
                if spots[i].position.y < 64 || spots[i].position.y > (SCREEN_HEIGHT - 64)
                    spots[i].speed.y *= -1.0f0
                end
            end
            
            # Send the updated position to the shader
            SetShaderValue(shdrSpot, spots[i].positionLoc, Ref(spots[i].position), SHADER_UNIFORM_VEC2)
        end

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(DARKBLUE)

            # Draw stars and moving textures
            for i in 1:MAX_STARS
                DrawRectangle(round(Int, stars[i].position.x), round(Int, stars[i].position.y), 2, 2, WHITE)
            end

            for i in 0:15
                posX = (SCREEN_WIDTH/2.0) + cos((frameCounter + i*8)/51.45)*(SCREEN_WIDTH/2.2) - 32
                posY = (SCREEN_HEIGHT/2.0) + sin((frameCounter + i*8)/17.87)*(SCREEN_HEIGHT/4.2)
                DrawTexture(texRay, round(Int, posX), round(Int, posY), WHITE)
            end

            # Apply the spotlight shader to a full-screen rectangle
            BeginShaderMode(shdrSpot)
                DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, WHITE)
            EndShaderMode()

            # Draw UI text on top
            DrawFPS(10, 10)
            DrawText("Move the mouse!", 10, 30, 20, GREEN)
            DrawText("Pitch Black", round(Int, SCREEN_WIDTH * 0.2), div(SCREEN_HEIGHT, 2), 20, GREEN)
            DrawText("Dark", round(Int, SCREEN_WIDTH * 0.66), div(SCREEN_HEIGHT, 2), 20, GREEN)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadTexture(texRay)
    UnloadShader(shdrSpot)
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()