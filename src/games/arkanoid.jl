module Arkanoid

using RaylibWrapper
#----------------------------------------------------------------------------------
# Some Defines
#----------------------------------------------------------------------------------
const PLAYER_MAX_LIFE = 5
const LINES_OF_BRICKS = 5
const BRICKS_PER_LINE = 20

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
mutable struct Player
    position::Vector2
    size::Vector2
    life::Int
end

mutable struct Ball
    position::Vector2
    speed::Vector2
    radius::Int
    active::Bool
end

mutable struct Brick
    position::Vector2
    active::Bool
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

gameOver = false
pause = false

player = Player(Vector2(0, 0), Vector2(0, 0), 0)
ball = Ball(Vector2(0, 0), Vector2(0, 0), 0, false)
brick = Base.Matrix{Brick}(undef, LINES_OF_BRICKS, BRICKS_PER_LINE)
brickSize = Vector2(0, 0)

#------------------------------------------------------------------------------------
# Module Functions Definitions
#------------------------------------------------------------------------------------

# Initialize game variables
function InitGame()
    global brickSize, player, ball, brick, gameOver, pause

    brickSize = Vector2(GetScreenWidth() / BRICKS_PER_LINE, 40)

    # Initialize player
    player.position = Vector2(screenWidth / 2, screenHeight * 7 / 8)
    player.size = Vector2(screenWidth / 10, 20)
    player.life = PLAYER_MAX_LIFE

    # Initialize ball
    ball.radius = 7
    ball.active = false
    ball.position = Vector2(player.position.x, player.position.y - player.size.y / 2 - ball.radius)
    ball.speed = Vector2(0, 0)

    # Initialize bricks
    initialDownPosition = 50
    for i in 1:LINES_OF_BRICKS
        for j in 1:BRICKS_PER_LINE
            brick[i, j] = Brick(
                Vector2(j * brickSize.x - brickSize.x / 2, i * brickSize.y + initialDownPosition),
                true
            )
        end
    end
    
    gameOver = false
    pause = false
end

# Update game (one frame)
function UpdateGame()
    global gameOver, pause, player, ball, brick

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            # Player movement
            if IsKeyDown(KEY_LEFT)
                player.position.x -= 5
            end
            if (player.position.x - player.size.x / 2) <= 0
                player.position.x = player.size.x / 2
            end
            if IsKeyDown(KEY_RIGHT)
                player.position.x += 5
            end
            if (player.position.x + player.size.x / 2) >= screenWidth
                player.position.x = screenWidth - player.size.x / 2
            end

            # Ball launching
            if !ball.active
                if IsKeyPressed(KEY_SPACE)
                    ball.active = true
                    ball.speed = Vector2(0, -5)
                end
            end

            # Ball movement
            if ball.active
                ball.position.x += ball.speed.x
                ball.position.y += ball.speed.y
            else
                ball.position = Vector2(player.position.x, player.position.y - player.size.y / 2 - ball.radius)
            end

            # Collision: ball vs walls
            if (ball.position.x + ball.radius >= screenWidth) || (ball.position.x - ball.radius <= 0)
                ball.speed.x *= -1
            end
            if (ball.position.y - ball.radius <= 0)
                ball.speed.y *= -1
            end
            if (ball.position.y + ball.radius >= screenHeight)
                ball.speed = Vector2(0, 0)
                ball.active = false
                player.life -= 1
            end

            # Collision: ball vs player
            if CheckCollisionCircleRec(ball.position, ball.radius, Rectangle(player.position.x - player.size.x / 2, player.position.y - player.size.y / 2, player.size.x, player.size.y))
                if ball.speed.y > 0
                    ball.speed.y *= -1
                    ball.speed.x = (ball.position.x - player.position.x) / (player.size.x / 2) * 5
                end
            end

            # Collision: ball vs bricks
            for i in 1:LINES_OF_BRICKS
                for j in 1:BRICKS_PER_LINE
                    if brick[i, j].active
                        brick_pos = brick[i, j].position
                        
                        # Hit below
                        if ((ball.position.y - ball.radius) <= (brick_pos.y + brickSize.y/2)) &&
                           ((ball.position.y - ball.radius) > (brick_pos.y + brickSize.y/2 + ball.speed.y)) &&
                           ((abs(ball.position.x - brick_pos.x)) < (brickSize.x/2 + ball.radius*2/3)) && (ball.speed.y < 0)
                            brick[i,j].active = false
                            ball.speed.y *= -1
                        # Hit above
                        elseif ((ball.position.y + ball.radius) >= (brick_pos.y - brickSize.y/2)) &&
                               ((ball.position.y + ball.radius) < (brick_pos.y - brickSize.y/2 + ball.speed.y)) &&
                               ((abs(ball.position.x - brick_pos.x)) < (brickSize.x/2 + ball.radius*2/3)) && (ball.speed.y > 0)
                            brick[i,j].active = false
                            ball.speed.y *= -1
                        # Hit left
                        elseif ((ball.position.x + ball.radius) >= (brick_pos.x - brickSize.x/2)) &&
                               ((ball.position.x + ball.radius) < (brick_pos.x - brickSize.x/2 + ball.speed.x)) &&
                               ((abs(ball.position.y - brick_pos.y)) < (brickSize.y/2 + ball.radius*2/3)) && (ball.speed.x > 0)
                            brick[i,j].active = false
                            ball.speed.x *= -1
                        # Hit right
                        elseif ((ball.position.x - ball.radius) <= (brick_pos.x + brickSize.x/2)) &&
                               ((ball.position.x - ball.radius) > (brick_pos.x + brickSize.x/2 + ball.speed.x)) &&
                               ((abs(ball.position.y - brick_pos.y)) < (brickSize.y/2 + ball.radius*2/3)) && (ball.speed.x < 0)
                            brick[i,j].active = false
                            ball.speed.x *= -1
                        end
                    end
                end
            end

            # Game over logic
            if player.life <= 0
                gameOver = true
            else
                # Win condition: check if all bricks are destroyed
                bricks_left = false
                for i in 1:LINES_OF_BRICKS
                    for j in 1:BRICKS_PER_LINE
                        if brick[i, j].active
                            bricks_left = true
                            break
                        end
                    end
                    if bricks_left break end
                end
                if !bricks_left
                    gameOver = true
                end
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
        # Draw player
        DrawRectangle(round(Int, player.position.x - player.size.x/2), round(Int, player.position.y - player.size.y/2), round(Int, player.size.x), round(Int, player.size.y), BLACK)

        # Draw player lives
        for i in 1:player.life
            DrawRectangle(20 + 40*(i-1), screenHeight - 30, 35, 10, LIGHTGRAY)
        end

        # Draw ball
        DrawCircleV(ball.position, ball.radius, MAROON)

        # Draw bricks
        for i in 1:LINES_OF_BRICKS
            for j in 1:BRICKS_PER_LINE
                if brick[i, j].active
                    color = (i + j) % 2 == 0 ? GRAY : DARKGRAY
                    DrawRectangle(
                        round(Int, brick[i, j].position.x - brickSize.x / 2),
                        round(Int, brick[i, j].position.y - brickSize.y / 2),
                        round(Int, brickSize.x),
                        round(Int, brickSize.y),
                        color
                    )
                end
            end
        end

        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText("PRESS [ENTER] TO PLAY AGAIN", GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2, GetScreenHeight() ÷ 2 - 50, 20, GRAY)
    end

    EndDrawing()
end

# Unload game variables
function UnloadGame()
    # Not used in this simple example
end

# Update and Draw (one frame)
function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    InitWindow(screenWidth, screenHeight, "classic game: arkanoid")
    InitGame()
    SetTargetFPS(60)
    SetTraceLogLevel(RL_LOG_ALL)

    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

# Run the game
main()
end