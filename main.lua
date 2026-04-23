--[[
Name:Eye.
Developer_Name:Amric Christopher.
Email:amricchristopherprogrammer@gmail.com.
Discription:Simple But Fast Image Viewing Software.
]] -- Main
io.stdout:setvbuf("no")
local winx, winy = love.graphics.getDimensions()
function resize(w, h) winx, winy = w, h end
local utf8 = require("utf8")
local img = {}
local inputbox = {}
local fontheight = nil
local tmp = nil
function love.load()
    font = love.graphics.newFont("font/JetBrainsMono-Light.ttf", 15)
    love.graphics.setFont(font)
    fontheight = font:getHeight()
    -- Text Box
    inputbox.txt = ""
    inputbox.show = false
    love.keyboard.setKeyRepeat(true)
    -- Border Line Widht
    love.graphics.setLineWidth(2)
    -- Img 
    img.load = false
    img.open = nil
    img.scalex = 1
    img.scaley = 1
    img.scalespeed = 1
    img.w = nil
    img.h = nil
    img.error = false
    img.errormsg = nil
    img.fitx = nil
    img.fity = nil
    img.fit = nil
end
function love.textinput(t) inputbox.txt = inputbox.txt .. t end
function love.keypressed(key)
    if (key == "o" and love.keyboard.isDown("lctrl") and inputbox.show == false) then
        inputbox.show = true
    elseif (key == "o" and love.keyboard.isDown("lctrl") and inputbox.show ==
        true) then
        inputbox.show = false
    end
    if (key == "return" and inputbox.show == true) then
        tmp = inputbox.txt
        inputbox.txt = ""
        inputbox.show = false
        local result, file = pcall(love.graphics.newImage, tmp)
        if (result) then
            img.open = file
            img.load = true
            img.error = false
            img.w = img.open:getWidth()
            img.h = img.open:getHeight()
            img.x = winx / 2
            img.y = winy / 2
            img.speed = 500
            img.errormsg = nil
        else
            img.errormsg = "Error Opening File: " .. tmp
            img.error = true
            img.load = false
        end
    end
    if key == "backspace" then
        local byteoffset = utf8.offset(inputbox.txt, -1)

        if byteoffset then
            inputbox.txt = string.sub(inputbox.txt, 1, byteoffset - 1)
        end
    end
    if (img.load == true) then

        if (key == "up" and love.keyboard.isDown("lctrl")) then
            img.scalex = img.scalex + 1
            img.scaley = img.scaley + 1
        end

        if (key == "down" and love.keyboard.isDown("lctrl")) then
            if (img.scalex >= 2 and img.scaley >= 2) then
                img.scalex = img.scalex - 1
                img.scaley = img.scaley - 1
                print(img.scalex)
            elseif (img.scalex <= 2 and img.scaley <= 2) then
                img.scalex = 1
                img.scaley = 1
            end
        end
    end
    if (key == "escape") then love.event.quit() end
end
function love.update(dt)
    if (img.load == true) then
        if (img.w >= winx and img.h >= winy or (img.w * img.scalex) >= winx or
            (img.h * img.scaley) >= winy) then
            img.movepixel = (img.speed * img.scalex) * dt
            if (love.keyboard.isDown("w") and love.keyboard.isDown("lctrl")) then
                img.y = img.y + img.movepixel
            end
            if (love.keyboard.isDown("s") and love.keyboard.isDown("lctrl")) then
                img.y = img.y - img.movepixel
            end
            if (love.keyboard.isDown("a") and love.keyboard.isDown("lctrl")) then
                img.x = img.x + img.movepixel
            end
            if (love.keyboard.isDown("d") and love.keyboard.isDown("lctrl")) then
                img.x = img.x - img.movepixel
            end
            if (love.keyboard.isDown("f") and love.keyboard.isDown("lctrl")) then
                img.fitx = (winx / img.w)
                img.fity = (winy / img.h)
                img.fit = math.min(img.fitx, img.fity)
                img.scalex = img.fit
                img.scaley = img.fit
            end
        end
    end
end
function love.draw()
    if (img.error == true) then
        love.graphics.setColor(love.math.colorFromBytes(255, 69, 69))
        love.graphics.print(img.errormsg, 5, 5)
    end
    if (img.load == true) then
        love.graphics.draw(img.open, img.x, img.y, 0, img.scalex, img.scaley,
                           img.w / 2, img.h / 2)
    end
    if (inputbox.show == true) then
        img.errormsg = nil
        img.error = false
        local rect = {}
        local text = {}
        rect.w, rect.h = (winx - 3), (fontheight + 30)
        rect.x, rect.y = 2, (winy - rect.h) - 2
        text.x = rect.x + 2
        text.y = (rect.y + fontheight) - 5
        rect.w, rect.h = (winx - 3), (fontheight + 30)
        rect.x, rect.y = 2, (winy - rect.h) - 2
        local textlimit = string.sub(inputbox.txt, 1, 60)
        love.graphics.setColor(love.math.colorFromBytes(0, 0, 0))
        love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h)
        love.graphics.setColor(love.math.colorFromBytes(255, 255, 255))
        love.graphics.rectangle("line", rect.x, rect.y, rect.w, rect.h)
        love.graphics.printf(textlimit, text.x, text.y, winx, "center")
    elseif (inputbox.show == false) then
        love.event.clear()
    end
end
