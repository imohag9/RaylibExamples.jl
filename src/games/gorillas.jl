module Gorillas
using RaylibWrapper
using Printf

#----------------------------------------------------------------------------------
# Some Defines
#----------------------------------------------------------------------------------
const MAX_BUILDINGS = 15
const MAX_EXPLOSIONS = 200
const MAX_PLAYERS = 2

const BUILDING_RELATIVE_ERROR = 30
const BUILDING_MIN_RELATIVE_HEIGHT = 20
const BUILDING_MAX_RELATIVE_HEIGHT = 60
const BUILDING_MIN_GRAYSCALE_COLOR = 120
const BUILDING_MAX_GRAYSCALE_COLOR = 200

const MIN_PLAYER_POSITION = 5
const MAX_PLAYER_POSITION = 20

const GRAVITY = 9.81
const DELTA_FPS = 60

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
mutable struct Player
    position::Vector2
    size::Vector2
    aimingPoint::Vector2
    aimingAngle::Int
    aimingPower::Int
    previousPoint::Vector2
    previousAngle::Int
    previousPower::Int
    impactPoint::Vector2
    isLeftTeam::Bool
    isPlayer::Bool
    isAlive::Bool
end

mutable struct Building
    rectangle::Rectangle
    color::Color
end

mutable struct Explosion
    position::Vector2
    radius::Int
    active::Bool
end

mutable struct Ball
    position::Vector2
    speed::Vector2
    radius::Int
    active::Bool
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

gameOver = false
pause = false

players = [Player(Vector2(0,0), Vector2(0,0), Vector2(0,0), 0, 0, Vector2(0,0), 0, 0, Vector2(0,0), false, false, false) for _ in 1:MAX_PLAYERS]
buildings = [Building(Rectangle(0,0,0,0), BLACK) for _ in 1:MAX_BUILDINGS]
explosions = [Explosion(Vector2(0,0), 0, false) for _ in 1:MAX_EXPLOSIONS]
ball = Ball(Vector2(0,0), Vector2(0,0), 0, false)

playerTurn = 1 # Using 1-based indexing for turns
ballOnAir = false
explosionNumber = 1 # To keep track of the next available explosion slot

#------------------------------------------------------------------------------------
# Module Functions Declaration
#------------------------------------------------------------------------------------

# Forward declarations for clarity
function InitGame() end
function UpdateGame() end
function DrawGame() end
function UnloadGame() end
function UpdateDrawFrame() end
function InitBuildings() end
function InitPlayers() end
function UpdatePlayer(playerTurn::Int) end
function UpdateBall(playerTurn::Int) end

# Initialize buildings
function InitBuildings()
    global buildings
    currentWidth = 0

    relativeWidth = 100 / (100 - BUILDING_RELATIVE_ERROR)
    buildingWidthMean = (screenWidth * relativeWidth / MAX_BUILDINGS) + 1

    for i in 1:MAX_BUILDINGS
        # Horizontal generation
        buildings[i].rectangle.x = currentWidth
        buildings[i].rectangle.width = GetRandomValue(
            round(Int, buildingWidthMean * (100 - BUILDING_RELATIVE_ERROR / 2) / 100) + 1,
            round(Int, buildingWidthMean * (100 + BUILDING_RELATIVE_ERROR) / 100)
        )
        currentWidth += buildings[i].rectangle.width

        # Vertical generation
        currentHeight = GetRandomValue(BUILDING_MIN_RELATIVE_HEIGHT, BUILDING_MAX_RELATIVE_HEIGHT)
        buildings[i].rectangle.y = screenHeight - (screenHeight * currentHeight / 100)
        buildings[i].rectangle.height = screenHeight * currentHeight / 100 + 1

        # Color generation
        grayLevel = GetRandomValue(BUILDING_MIN_GRAYSCALE_COLOR, BUILDING_MAX_GRAYSCALE_COLOR)
        buildings[i].color = Color(grayLevel, grayLevel, grayLevel, 255)
    end
end

# Initialize players
function InitPlayers()
    global players, buildings
    for i in 1:MAX_PLAYERS
        players[i].isAlive = true
        players[i].isLeftTeam = (i % 2 != 0) # Player 1 is left, Player 2 is right
        players[i].isPlayer = true
        players[i].size = Vector2(40, 40)

        # Set position
        if players[i].isLeftTeam
            players[i].position.x = GetRandomValue(screenWidth * MIN_PLAYER_POSITION ÷ 100, screenWidth * MAX_PLAYER_POSITION ÷ 100)
        else
            players[i].position.x = screenWidth - GetRandomValue(screenWidth * MIN_PLAYER_POSITION ÷ 100, screenWidth * MAX_PLAYER_POSITION ÷ 100)
        end

        # Place player on top of a building
        for j in 1:MAX_BUILDINGS
            if buildings[j].rectangle.x > players[i].position.x
                players[i].position.x = buildings[j-1].rectangle.x + buildings[j-1].rectangle.width / 2
                players[i].position.y = buildings[j-1].rectangle.y - players[i].size.y / 2
                break
            end
        end

        # Reset aiming stats
        players[i].aimingPoint = players[i].position
        players[i].previousPoint = players[i].position
        players[i].previousAngle = 0
        players[i].previousPower = 0
        players[i].aimingAngle = 0
        players[i].aimingPower = 0
        players[i].impactPoint = Vector2(-100, -100)
    end
end

# Initialize game variables
function InitGame()
    global ball, ballOnAir, explosions
    ball.radius = 10
    ballOnAir = false
    ball.active = false

    InitBuildings()
    InitPlayers()

    for i in 1:MAX_EXPLOSIONS
        explosions[i] = Explosion(Vector2(0, 0), 30, false)
    end
end

# Update player aiming
function UpdatePlayer(turn::Int)
    global players, ball
    player = players[turn]
    mousePos = GetMousePosition()

    # Check if aiming is in a valid quadrant
    if mousePos.y <= player.position.y &&
       ((player.isLeftTeam && mousePos.x >= player.position.x) || (!player.isLeftTeam && mousePos.x <= player.position.x))

        # Calculate aiming power (distance)
        player.aimingPower = round(Int, sqrt((player.position.x - mousePos.x)^2 + (player.position.y - mousePos.y)^2))
        
        # Calculate aiming angle
        if player.aimingPower > 0
            player.aimingAngle = round(Int, asin((player.position.y - mousePos.y) / player.aimingPower) * RAD2DEG)
        else
            player.aimingAngle = 0
        end
        player.aimingPoint = mousePos

        # Fire the ball
        if IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
            player.previousPoint = player.aimingPoint
            player.previousPower = player.aimingPower
            player.previousAngle = player.aimingAngle
            ball.position = player.position
            return true
        end
    else
        # Reset aim if mouse is in an invalid position
        player.aimingPoint = player.position
        player.aimingPower = 0
        player.aimingAngle = 0
    end
    return false
end

# Update ball physics and collision
function UpdateBall(turn::Int)
    global ball, players, buildings, explosions, explosionNumber
    
    player = players[turn]

    if !ball.active
        angle_rad = player.previousAngle * DEG2RAD
        power_factor = player.previousPower * 3 / DELTA_FPS
        
        if player.isLeftTeam
            ball.speed.x = cos(angle_rad) * power_factor
        else
            ball.speed.x = -cos(angle_rad) * power_factor
        end
        ball.speed.y = -sin(angle_rad) * power_factor
        ball.active = true
    end

    # Update ball position and apply gravity
    ball.position.x += ball.speed.x
    ball.position.y += ball.speed.y
    ball.speed.y += GRAVITY / DELTA_FPS

    # Check collision with screen boundaries
    if ball.position.x + ball.radius < 0 || ball.position.x - ball.radius > screenWidth
        return true
    end

    # Player collision
    for i in 1:MAX_PLAYERS
        if CheckCollisionCircleRec(ball.position, ball.radius, Rectangle(players[i].position.x - players[i].size.x/2, players[i].position.y - players[i].size.y/2, players[i].size.x, players[i].size.y))
            if i != turn # Can't hit yourself
                player.impactPoint = Vector2(ball.position.x, ball.position.y + ball.radius)
                players[i].isAlive = false
                return true
            end
        end
    end

    # Building collision
    for i in 1:MAX_BUILDINGS
        if CheckCollisionCircleRec(ball.position, ball.radius, buildings[i].rectangle)
            # Avoid collision if already inside an existing explosion
            for exp in explosions
                if exp.active && CheckCollisionCircles(ball.position, ball.radius, exp.position, exp.radius - ball.radius)
                    return false
                end
            end
            
            player.impactPoint = Vector2(ball.position.x, ball.position.y + ball.radius)
            
            # Create a new explosion
            explosions[explosionNumber].position = player.impactPoint
            explosions[explosionNumber].active = true
            explosionNumber = (explosionNumber % MAX_EXPLOSIONS) + 1
            
            return true
        end
    end

    return false
end

# Update game logic for one frame
function UpdateGame()
    global pause, gameOver, ballOnAir, playerTurn

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            if !ballOnAir
                ballOnAir = UpdatePlayer(playerTurn)
            else
                if UpdateBall(playerTurn)
                    leftTeamAlive = false
                    rightTeamAlive = false
                    for p in players
                        if p.isAlive
                            if p.isLeftTeam; leftTeamAlive = true; end
                            if !p.isLeftTeam; rightTeamAlive = true; end
                        end
                    end

                    if leftTeamAlive && rightTeamAlive
                        ballOnAir = false
                        ball.active = false
                        playerTurn = (playerTurn % MAX_PLAYERS) + 1
                    else
                        gameOver = true
                    end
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

# Draw game for one frame
function DrawGame()
    BeginDrawing()
    ClearBackground(RAYWHITE)

    if !gameOver
        # Draw buildings
        for b in buildings
            DrawRectangleRec(b.rectangle, b.color)
        end

        # Draw explosions
        for exp in explosions
            if exp.active
                DrawCircle(round(Int, exp.position.x), round(Int, exp.position.y), exp.radius, RAYWHITE)
            end
        end

        # Draw players
        for p in players
            if p.isAlive
                color = p.isLeftTeam ? BLUE : RED
                DrawRectangle(round(Int, p.position.x - p.size.x/2), round(Int, p.position.y - p.size.y/2), round(Int, p.size.x), round(Int, p.size.y), color)
            end
        end

        # Draw ball
        if ball.active
            DrawCircle(round(Int, ball.position.x), round(Int, ball.position.y), ball.radius, MAROON)
        end

        # Draw aiming lines
        if !ballOnAir
            player = players[playerTurn]
            p1 = Vector2(player.position.x - player.size.x/4, player.position.y - player.size.y/4)
            p2 = Vector2(player.position.x + player.size.x/4, player.position.y + player.size.y/4)
            
            if !player.isLeftTeam
                p1, p2 = p2, p1 # Swap points for right-side player
            end

            DrawTriangle(p1, p2, player.previousPoint, GRAY)
            DrawTriangle(p1, p2, player.aimingPoint, player.isLeftTeam ? DARKBLUE : MAROON)
        end
        
        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText("PRESS [ENTER] TO PLAY AGAIN", GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2, GetScreenHeight() ÷ 2 - 50, 20, GRAY)
    end

    EndDrawing()
end

# Unload game assets
function UnloadGame()
    # Not used in this example
end

# Update and draw one frame
function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    InitWindow(screenWidth, screenHeight, "classic game: gorilas")
    InitGame()
    SetTargetFPS(60)

    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

# Run the main function
main()

end