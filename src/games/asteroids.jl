module Asteroids
using RaylibWrapper

#----------------------------------------------------------------------------------
# Some Defines
#----------------------------------------------------------------------------------
const PLAYER_BASE_SIZE = 20.0
const PLAYER_SPEED = 6.0
const PLAYER_MAX_SHOOTS = 10

const METEORS_SPEED = 2
const MAX_BIG_METEORS = 4
const MAX_MEDIUM_METEORS = 8
const MAX_SMALL_METEORS = 16

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
mutable struct Player
    position::Vector2
    speed::Vector2
    acceleration::Float32
    rotation::Float32
    collider::Vector3 # x, y, radius
    color::Color
end

mutable struct Shoot
    position::Vector2
    speed::Vector2
    radius::Float32
    rotation::Float32
    lifeSpawn::Int
    active::Bool
    color::Color
end

mutable struct Meteor
    position::Vector2
    speed::Vector2
    radius::Float32
    active::Bool
    color::Color
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

gameOver = false
pause = false
victory = false

shipHeight = 0.0

player = Player(Vector2(0,0), Vector2(0,0), 0.0, 0.0, Vector3(0,0,0), BLACK)
shoots = [Shoot(Vector2(0,0), Vector2(0,0), 0.0, 0.0, 0, false, BLACK) for _ in 1:PLAYER_MAX_SHOOTS]
bigMeteors = [Meteor(Vector2(0,0), Vector2(0,0), 0.0, false, BLACK) for _ in 1:MAX_BIG_METEORS]
mediumMeteors = [Meteor(Vector2(0,0), Vector2(0,0), 0.0, false, BLACK) for _ in 1:MAX_MEDIUM_METEORS]
smallMeteors = [Meteor(Vector2(0,0), Vector2(0,0), 0.0, false, BLACK) for _ in 1:MAX_SMALL_METEORS]

midMeteorsCount = 0
smallMeteorsCount = 0
destroyedMeteorsCount = 0

#------------------------------------------------------------------------------------
# Module Functions Definitions
#------------------------------------------------------------------------------------

# Initialize game variables
function InitGame()
    global victory, pause, shipHeight, player, shoots, bigMeteors, mediumMeteors, smallMeteors
    global midMeteorsCount, smallMeteorsCount, destroyedMeteorsCount

    victory = false
    pause = false
    shipHeight = (PLAYER_BASE_SIZE / 2) / tan(20 * DEG2RAD)

    # Initialize player
    player.position = Vector2(screenWidth / 2, screenHeight / 2 - shipHeight / 2)
    player.speed = Vector2(0, 0)
    player.acceleration = 0.0
    player.rotation = 0.0
    player.collider = Vector3(player.position.x + sin(player.rotation * DEG2RAD) * (shipHeight / 2.5), 
                              player.position.y - cos(player.rotation * DEG2RAD) * (shipHeight / 2.5), 12)
    player.color = LIGHTGRAY
    
    destroyedMeteorsCount = 0

    # Initialize shoots
    for i in 1:PLAYER_MAX_SHOOTS
        shoots[i] = Shoot(Vector2(0,0), Vector2(0,0), 2.0, 0.0, 0, false, WHITE)
    end

    # Initialize big meteors
    for i in 1:MAX_BIG_METEORS
        posx = GetRandomValue(0, screenWidth)
        while screenWidth/2 - 150 < posx < screenWidth/2 + 150
            posx = GetRandomValue(0, screenWidth)
        end
        
        posy = GetRandomValue(0, screenHeight)
        while screenHeight/2 - 150 < posy < screenHeight/2 + 150
            posy = GetRandomValue(0, screenHeight)
        end
        
        velx = GetRandomValue(-METEORS_SPEED, METEORS_SPEED)
        vely = GetRandomValue(-METEORS_SPEED, METEORS_SPEED)
        while velx == 0 && vely == 0
            velx = GetRandomValue(-METEORS_SPEED, METEORS_SPEED)
            vely = GetRandomValue(-METEORS_SPEED, METEORS_SPEED)
        end

        bigMeteors[i] = Meteor(Vector2(posx, posy), Vector2(velx, vely), 40.0, true, BLUE)
    end

    # Initialize medium and small meteors
    for i in 1:MAX_MEDIUM_METEORS
        mediumMeteors[i] = Meteor(Vector2(-100,-100), Vector2(0,0), 20.0, false, BLUE)
    end
    for i in 1:MAX_SMALL_METEORS
        smallMeteors[i] = Meteor(Vector2(-100,-100), Vector2(0,0), 10.0, false, BLUE)
    end
    
    midMeteorsCount = 0
    smallMeteorsCount = 0
end

# Update game (one frame)
function UpdateGame()
    global gameOver, pause, victory, player, shoots, bigMeteors, mediumMeteors, smallMeteors
    global midMeteorsCount, smallMeteorsCount, destroyedMeteorsCount

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            # Player logic
            if IsKeyDown(KEY_LEFT) player.rotation -= 5 end
            if IsKeyDown(KEY_RIGHT) player.rotation += 5 end
            
            player.speed.x = sin(player.rotation * DEG2RAD) * PLAYER_SPEED
            player.speed.y = cos(player.rotation * DEG2RAD) * PLAYER_SPEED

            if IsKeyDown(KEY_UP)
                if player.acceleration < 1 
                    player.acceleration += 0.04
                end
            else
                if player.acceleration > 0 
                    player.acceleration -= 0.02 
                
                else
                    player.acceleration = 0
                end
            end
            if IsKeyDown(KEY_DOWN)
                if player.acceleration > 0 
                    player.acceleration -= 0.04 
                
                else
                     player.acceleration = 0
                end
            end

            player.position.x += player.speed.x * player.acceleration
            player.position.y -= player.speed.y * player.acceleration

            # Wall wrapping
            if player.position.x > screenWidth + shipHeight player.position.x = -shipHeight end
            if player.position.x < -shipHeight player.position.x = screenWidth + shipHeight end
            if player.position.y > screenHeight + shipHeight player.position.y = -shipHeight end
            if player.position.y < -shipHeight player.position.y = screenHeight + shipHeight end

            # Shooting
            if IsKeyPressed(KEY_SPACE)
                for i in 1:PLAYER_MAX_SHOOTS
                    if !shoots[i].active
                        shoots[i].position = Vector2(player.position.x + sin(player.rotation * DEG2RAD) * shipHeight,
                                                   player.position.y - cos(player.rotation * DEG2RAD) * shipHeight)
                        shoots[i].active = true
                        shoots[i].speed.x = 1.5 * sin(player.rotation * DEG2RAD) * PLAYER_SPEED
                        shoots[i].speed.y = 1.5 * cos(player.rotation * DEG2RAD) * PLAYER_SPEED
                        shoots[i].rotation = player.rotation
                        break
                    end
                end
            end

            # Shoots logic
            for i in 1:PLAYER_MAX_SHOOTS
                if shoots[i].active
                    shoots[i].lifeSpawn += 1
                    shoots[i].position.x += shoots[i].speed.x
                    shoots[i].position.y -= shoots[i].speed.y
                    
                    if shoots[i].position.x > screenWidth + shoots[i].radius || shoots[i].position.x < -shoots[i].radius ||
                       shoots[i].position.y > screenHeight + shoots[i].radius || shoots[i].position.y < -shoots[i].radius ||
                       shoots[i].lifeSpawn >= 60
                        
                        shoots[i].active = false
                        shoots[i].lifeSpawn = 0
                    end
                end
            end

            # Player-Meteor collision
            player.collider = Vector3(player.position.x + sin(player.rotation * DEG2RAD) * (shipHeight/2.5), 
                                      player.position.y - cos(player.rotation * DEG2RAD) * (shipHeight/2.5), 12)
            
            for m in bigMeteors
                if m.active && CheckCollisionCircles(Vector2(player.collider.x, player.collider.y), player.collider.z, m.position, m.radius)
                    gameOver = true
                end
            end
            # ... and so on for medium and small meteors ...

            # Meteor movement and wrapping
            for m in (bigMeteors..., mediumMeteors..., smallMeteors...)
                if m.active
                    m.position.x += m.speed.x
                    m.position.y += m.speed.y
                    if m.position.x > screenWidth + m.radius m.position.x = -m.radius end
                    if m.position.x < -m.radius m.position.x = screenWidth + m.radius end
                    if m.position.y > screenHeight + m.radius m.position.y = -m.radius end
                    if m.position.y < -m.radius m.position.y = screenHeight + m.radius end
                end
            end

            # Shoots-Meteor collision
            for i in 1:PLAYER_MAX_SHOOTS
                if shoots[i].active
                    # Big Meteors
                    for a in 1:MAX_BIG_METEORS
                        if bigMeteors[a].active && CheckCollisionCircles(shoots[i].position, shoots[i].radius, bigMeteors[a].position, bigMeteors[a].radius)
                            shoots[i].active = false; shoots[i].lifeSpawn = 0
                            bigMeteors[a].active = false; destroyedMeteorsCount += 1
                            
                            for j in 1:2
                                midMeteorsCount += 1
                                angle = shoots[i].rotation * DEG2RAD
                                mediumMeteors[midMeteorsCount].position = bigMeteors[a].position
                                if j == 1
                                    mediumMeteors[midMeteorsCount].speed = Vector2(cos(angle)*METEORS_SPEED*-1, sin(angle)*METEORS_SPEED*-1)
                                else
                                    mediumMeteors[midMeteorsCount].speed = Vector2(cos(angle)*METEORS_SPEED, sin(angle)*METEORS_SPEED)
                                end
                                mediumMeteors[midMeteorsCount].active = true
                            end
                            break # Go to next shoot
                        end
                    end
                    # Medium Meteors ...
                    # Small Meteors ...
                end
            end

            if destroyedMeteorsCount == MAX_BIG_METEORS + MAX_MEDIUM_METEORS + MAX_SMALL_METEORS
                victory = true
            end
        end
    else
        if IsKeyPressed(KEY_ENTER)
            InitGame()
            gameOver = false
        end
    end
end

# Draw game (one frame)
function DrawGame()
    BeginDrawing()
    ClearBackground(RAYWHITE)

    if !gameOver
        # Draw spaceship
        v1 = Vector2(player.position.x + sin(player.rotation * DEG2RAD) * shipHeight, 
                      player.position.y - cos(player.rotation * DEG2RAD) * shipHeight)
        v2 = Vector2(player.position.x - cos(player.rotation * DEG2RAD) * (PLAYER_BASE_SIZE / 2),
                      player.position.y - sin(player.rotation * DEG2RAD) * (PLAYER_BASE_SIZE / 2))
        v3 = Vector2(player.position.x + cos(player.rotation * DEG2RAD) * (PLAYER_BASE_SIZE / 2),
                      player.position.y + sin(player.rotation * DEG2RAD) * (PLAYER_BASE_SIZE / 2))
        DrawTriangle(v1, v2, v3, MAROON)

        # Draw meteors
        for m in (bigMeteors..., mediumMeteors..., smallMeteors...)
            if m.active
                DrawCircleV(m.position, m.radius, DARKGRAY)
            else
                DrawCircleV(m.position, m.radius, Fade(LIGHTGRAY, 0.3))
            end
        end

        # Draw shoots
        for s in shoots
            if s.active DrawCircleV(s.position, s.radius, BLACK) end
        end

        if victory
            DrawText("VICTORY", screenWidth ÷ 2 - MeasureText("VICTORY", 20) ÷ 2, screenHeight ÷ 2, 20, LIGHTGRAY)
        end
        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText("PRESS [ENTER] TO PLAY AGAIN", GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2, GetScreenHeight() ÷ 2 - 50, 20, GRAY)
    end
    EndDrawing()
end

function UnloadGame() end

function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

function main()
    InitWindow(screenWidth, screenHeight, "classic game: asteroids")
    InitGame()
    SetTargetFPS(60)

    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

main()
end