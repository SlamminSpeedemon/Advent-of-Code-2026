--add 10 mins to time
--local file = fs.open('day3Input.txt', 'r')
local file = fs.open('day3Test.txt', 'r')
local data = {}

while true do
    local line = file.readLine()
    if line == nil then
        break
    end

    data[#data+1] = line
    print(line)
end
file.close()

for i,v in ipairs(data) do
    local t={}
    v:gsub(".",function(c) table.insert(t,c) end)
    data[i] = t
end

--part 1
local sym = '#'

local function findSquares(array, xStart, yStart)
    --determines how many squares are present for a certain x,y location
    --note this will only iterate from top left to bottom right, to prevent double counting

    if xStart == #array or yStart == #array[1] then
        return 0
    end

    local squareCount = 0
    local maxIterations = 0

    if #array-xStart >= #array[1]-yStart then
        maxIterations = #array[1]-yStart+1
    elseif #array-xStart <= #array[1]-yStart then
        maxIterations = #array-xStart+1
    end

    
    --print('for start of '..xStart..' '..yStart..': '..maxIterations)
    for i = 1,maxIterations do
        --check if square
        local xCheck = xStart + i
        local yCheck = yStart + i
        --check if current is '#'
        --print(array[xCheck][yStart])

        if xCheck > #array then
            goto continue
        end

        if yCheck > #array[1] then
            goto continue
        end

        if array[xStart][yStart] == sym then
            if array[xCheck][yStart] == sym then
                if array[xStart][yCheck] == sym then
                    if array[xCheck][yCheck] == sym then
                        squareCount = squareCount + 1
                    end
                end
            end
        else
            --if current is not #, then just exit, save comp time
            return 0
        end

        ::continue::
    end

    -- --add a special check for the ends of the box
    -- if array[xStart][yStart] == sym and xStart ~= #array and yStart ~= #array[1] then
    --     if array[#array][yStart] == sym then
    --         if array[xStart][#array[1]] == sym then
    --             if array[#array][#array[1]] == sym then
    --                 squareCount = squareCount + 1
    --             end
    --         end
    --     end
    -- end

    return squareCount
end

-- iterate through data
local totalSquareCount = 0
for i,v in ipairs(data) do
    for j,v2 in ipairs(v) do
        --print('j is '..j)
        local squares = findSquares(data, i, j)
        --print('\ncurrent entry is '..tostring(v))
        --print('current char is '..v2)
        --print(tostring(i)..' '..tostring(j)..' has '..squares)
        totalSquareCount = totalSquareCount + squares
    end
end

print('unrotated pattern has '..totalSquareCount..' squares')

--part 2

local function rotate(array, rotAngle)
    --move all items as per rotAngle in radians

    --identify center
    local centerCord = math.floor(#array/2+0.5)

    --make new array bigger than original by 1.5 ( more than sqrt(2)) times
    local scaleFactor = 2
    local rotatedArray = {}
    for i = 1, scaleFactor*#array do
        local line = {}
        for j = 1, scaleFactor*#array[1] do
            line[#line+1] = '.'
        end
        rotatedArray[#rotatedArray+1] = line
    end
    local rotCenterCord = #rotatedArray/2 --guaranteed to be a whole number with scale factor of 2
    --print('rot center is at '..rotCenterCord)


    for i, v in ipairs(array) do
        for j, v2 in ipairs(v) do
            if v2 == sym then
                local x = i-centerCord
                local y = j-centerCord

                --print(x..','..y)

                local dist = ( (i-centerCord)^2 + (j-centerCord)^2 )^0.5
                local angle = math.atan(y, x)

                --print(dist)
                --print(math.deg(angle)+360)

                local newAngle = angle + rotAngle
                --print(math.deg(newAngle)+360)

                local newX = dist*math.cos(newAngle)
                local newY = dist*math.sin(newAngle)

                --print('new cords '..newX..','..newY)

                newX = math.floor(newX+0.5)
                newY = math.floor(newY+0.5)

                --print('new cords '..newX..','..newY)

                rotatedArray[newX+rotCenterCord][newY+rotCenterCord] = sym
            end
        end
    end

    --print rotated array
    for _,line in ipairs(rotatedArray) do
        for _,char in ipairs(line) do
            --io.write(char)
        end
        --print()
    end

    return rotatedArray
end

--print('center is at '..tostring(#data/2+0.5))

local rotatedTotalSquares = 0
local totalInterationsCount = 1*#data


local scaleFactor = 2
local uniqueDatas = {}

for iterations = 0, totalInterationsCount do
    local angle = iterations*(math.pi/2-0.1)/(totalInterationsCount) --only do a quarter sweep to prevent double counting

    local rotData = rotate(data, angle)
    local isSame = false
    for k = 1, #uniqueDatas do
        local foundMatch = true
        for i = 1, scaleFactor*#data do
            for j = 1, scaleFactor*#data[1] do
                if rotData[i][j] ~= uniqueDatas[k][i][j] then
                    foundMatch = false
                end
            end
        end

        if foundMatch then
            isSame = true
        end
    end
    

    if not isSame then
        local totalSquareCount = 0

        --crop to original size
        local diff = 0
        if true then
            local rotCenterCord = #rotData/2
            local centerCord = math.floor(#data/2+0.5)

            diff = rotCenterCord-centerCord
        end


        for i,v in ipairs(rotData) do
            for j,v2 in ipairs(v) do
                if diff > 0 then
                    if i>diff and j>diff and i<#rotData-diff and j<#rotData[1]-diff then
                        local squares = findSquares(rotData, i, j)
                        totalSquareCount = totalSquareCount + squares
                    end
                else
                    local squares = findSquares(rotData, i, j)
                    totalSquareCount = totalSquareCount + squares
                end
                
            end
        end

        rotatedTotalSquares = rotatedTotalSquares + totalSquareCount

        uniqueDatas[#uniqueDatas+1] = rotData
    end
end

print('total rotated squares is '..rotatedTotalSquares)

local file = assert(io.open("day3output.txt", "w"))
for i,array in ipairs(uniqueDatas) do
    for j,line in ipairs(array) do
        for k, char in ipairs(line) do
            file:write(char)
        end
        file:write('\n')
    end
    
    local totalSquareCount = 0
    for i,v in ipairs(array) do
        for j,v2 in ipairs(v) do
            local squares = findSquares(array, i, j)
            totalSquareCount = totalSquareCount + squares
        end
    end


    file:write('total squares:'..totalSquareCount..'\n')
end

file:close()
