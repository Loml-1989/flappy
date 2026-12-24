GAME_WIDTH = 512
GAME_HEIGHT = 322
SCALE = 3
GRAVITY = 500
JUMP = -120
PIPE_SPEED = 60
PIPE_GAP = 60
DATABASE = "https://advant-sendmesmthing-default-rtdb.asia-southeast1.firebasedatabase.app"

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    love.window.setTitle("Flappy Bird")
    love.window.setMode(GAME_WIDTH * SCALE, GAME_HEIGHT * SCALE)

    birdImg = love.graphics.newImage("bird.png")
    pipeImg = love.graphics.newImage("pipe.png")

    slackId = ""
    highScore = 0
    savedScore = nil

    resetGame()
    state = "enter"
end

function resetGame()
    birdX = 32
    birdY = 150
    birdSpeed = 0
    pipes = {}
    score = 0
    timer = 0
    state = "start"
end

function spawnPipe()
    local pipe = {}
    pipe.x = GAME_WIDTH
    pipe.y = math.random(30, GAME_HEIGHT - PIPE_GAP - 30)
    pipe.passed = false
    table.insert(pipes, pipe)
end

function scoreUrl()
    return DATABASE .. "/scores/" .. slackId .. ".json"
end

function loadScore()
    local file = io.popen('curl -s --max-time 5 "' .. scoreUrl() .. '"')
    local result = file:read("*a")
    file:close()

    if result == "null" then
        savedScore = 0
    else
        savedScore = tonumber(result)
    end
    highScore = savedScore or 0
end

function saveScore()
    if savedScore and highScore > savedScore then
        os.execute('curl -s --max-time 5 -X PUT -d ' .. highScore .. ' "' .. scoreUrl() .. '"')
        savedScore = highScore
    end
end

function addToId(text)
    slackId = slackId .. string.upper((string.gsub(text, "[^%a%d]", "")))
end

function love.textinput(text)
    if state == "enter" then
        addToId(text)
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    elseif state == "enter" then
        if key == "return" then
            if slackId ~= "" then
                loadScore()
            end
            state = "start"
        elseif key == "backspace" then
            slackId = string.sub(slackId, 1, -2)
        elseif key == "v" and love.keyboard.isDown("lctrl", "rctrl", "lgui", "rgui") then
            addToId(love.system.getClipboardText())
        end
    elseif key == "space" or key == "up" then
        if state == "gameover" then
            resetGame()
        else
            state = "playing"
            birdSpeed = JUMP
        end
    elseif key == "c" then
        love.event.quit()
    end
end

function touching(x, y)
    return birdX + birdImg:getWidth() - 2 > x and
        birdX + 2 < x + pipeImg:getWidth() and
        birdY + birdImg:getHeight() - 2 > y and
        birdY + 2 < y + pipeImg:getHeight()
end

function love.update(dt)
    if state ~= "playing" then
        return
    end

    birdSpeed = birdSpeed + GRAVITY * dt
    birdY = birdY + birdSpeed * dt

    if birdY < 0 then
        birdY = 0
        birdSpeed = 0
    end

    if birdY + birdImg:getHeight() >= GAME_HEIGHT then
        birdY = GAME_HEIGHT - birdImg:getHeight()
        state = "gameover"
    end

    timer = timer + dt
    if timer >= 1.6 then
        spawnPipe()
        timer = 0
    end

    for i = #pipes, 1, -1 do
        local pipe = pipes[i]
        pipe.x = pipe.x - PIPE_SPEED * dt

        if touching(pipe.x, pipe.y - pipeImg:getHeight()) or touching(pipe.x, pipe.y + PIPE_GAP) then
            state = "gameover"
        end

        if pipe.passed == false and pipe.x + pipeImg:getWidth() < birdX then
            pipe.passed = true
            score = score + 1
            if score > highScore then
                highScore = score
            end
        end

        if pipe.x + pipeImg:getWidth() < 0 then
            table.remove(pipes, i)
        end
    end

    if state == "gameover" then
        saveScore()
    end
end

function love.draw()
    love.graphics.scale(SCALE, SCALE)
    love.graphics.clear(0.44, 0.77, 0.81)

    if state == "enter" then
        love.graphics.printf("Type or paste your SlackID, and then press ENTER\n(leave empty to skip)\n\n" .. slackId .. "|", 0, 80, GAME_WIDTH, "center")
        return
    end

    for i = 1, #pipes do
        love.graphics.draw(pipeImg, pipes[i].x, pipes[i].y, 0, 1, -1)
        love.graphics.draw(pipeImg, pipes[i].x, pipes[i].y + PIPE_GAP)
    end

    love.graphics.draw(birdImg, birdX, birdY)

    if state == "start" then
        love.graphics.printf("SPACE / UP", 0, 50, GAME_WIDTH, "center")
    elseif state == "playing" then
        love.graphics.printf(score, 0, 16, GAME_WIDTH, "center")
    else
        love.graphics.printf("GAME OVER\nI AM NOOB\nScore: " .. score .. "\nBest: " .. highScore, 0, 50, GAME_WIDTH, "center")
    end
end