local file = fs.open('day5Input.txt', 'r')
local rawData = {}

while true do
    local line = file.readLine()
    if line == nil then
        break
    end

    rawData[#rawData+1] = line
    --print(line)
end
file.close()

rawData = rawData[1]
local maxLimit = 10000

--functions
local function addDigit(disp, A)
    -- [A]
    --adds digit to end of current display
    if disp ~= 0 then
        if tonumber(tostring(disp)..tostring(A)) < maxLimit then
            return tonumber(tostring(disp)..tostring(A))
        else
            return disp
        end
    else
        return A
    end
end

local function multiplyBy(disp, A) 
    -- [*A]
    -- multiplies current display by value
    if disp*A < maxLimit then
        return disp*A
    else
        return disp
    end
end

local function divideBy(disp, A) 
    -- [/A]
    -- divides current display by value
    if math.floor(disp/A) < maxLimit then
        return math.floor(disp/A)
    else
        return disp
    end
end

local function swap(disp, A, B)
    -- [A -> B]
    -- swaps all digits of 'A' with 'B'
    -- expects numeric input
    disp = tostring(disp)

    local dispTable={}
    disp:gsub(".",function(c) table.insert(dispTable,c) end)
    
    for i, v in ipairs(dispTable) do
        if v == tostring(A) then
            dispTable[i] = B
        else 
            -- leave entry in disptable as is
        end
    end
    
    return tonumber(table.concat(dispTable))
end

local function getOctalRep(disp)
    -- [oct]
    -- converts current display into octal base 8 notation

    if disp == 0 then return 0 end

    if disp >= 4096 then return disp end

    local digits = {} --starts with smallest digit
    local currentDigit = 1

    --print(disp)

    while disp > 0 do
        digits[#digits+1] = (disp % (8^currentDigit)/(8^(currentDigit-1)))
        disp = disp - digits[#digits]*(8^(currentDigit-1))

        -- print('\t\t digits[end]: '..digits[#digits]..'\n\t\tdigit: '..currentDigit)
        -- print('\t\t disp: '..disp)
        -- local wait=read()

        currentDigit = currentDigit + 1
    end

    local digitsRightWay = {} --starts with largest digit
    for i = #digits, 1, -1 do
        digitsRightWay[#digitsRightWay+1] = tostring(digits[i])
    end
    
    return tonumber(table.concat(digitsRightWay))
end

local function backSpace(disp) 
    -- [bksp]
    -- removes the last digit from current entry
    local stringDisp = tostring(disp)

    if #stringDisp > 1 then
        return tonumber(string.sub(stringDisp, 1,#stringDisp-1))
    else
        return 0
    end
end

local function doNothing(disp)
    return disp
end

--part 1 code

--test cases
-- print('addDigit(2,3): '..addDigit(2,3))
-- print('multiplyBy(2,3): '..multiplyBy(2,3))
-- print('divideBy(16,3): '..divideBy(16,3))
-- print('swap(1681,1,3): '..swap(1681,1,3))
-- print('backSpace(8): '..backSpace(8))
-- print('backSpace(28): '..backSpace(28))

-- print('getOctalRep(8): '..getOctalRep(8))
-- print('getOctalRep(123): '..getOctalRep(123)) --expect 173
-- print('getOctalRep(173): '..getOctalRep(173)) --expect 255
-- print('getOctalRep(1681): '..getOctalRep(1681)) --expect 3221

-- parse input
local functionBank = {}

for entry in string.gmatch(rawData, "%[(.-)%]") do
    if #entry == 1 then
        --add entry to function bank, such that it calls addDigit( user specified input, tonumber(entry))
        local A = tonumber(entry)

        functionBank[#functionBank+1] = function(disp) 
            return addDigit(disp,A)
        end
    end

    if string.sub(entry, 1, 1) == '*' then
        local A = tonumber(string.sub(entry, 2, 2))
        --print('multiply is: '..A)

        functionBank[#functionBank+1] = function(disp) 
            return multiplyBy(disp,A)
        end
    end

    if string.sub(entry, 1, 1) == '/' then
        local A = tonumber(string.sub(entry, 2, 2))
        --print('divide is: '..A)

        functionBank[#functionBank+1] = function(disp) 
            return divideBy(disp,A)
        end
    end

    if string.sub(entry, 2, 3) == '->' then
        local A = tonumber(string.sub(entry, 1, 1))
        local B = tonumber(string.sub(entry, 4, 4))
        --print('swap is: '..A..'->'..B)

        functionBank[#functionBank+1] = function(disp) 
            return swap(disp,A,B)
        end
    end

    if string.sub(entry, 1, 1) == 'o' then
        functionBank[#functionBank+1] = function(disp) 
            return getOctalRep(disp)
        end
    end

    if string.sub(entry, 1, 1) == 'b' then
        functionBank[#functionBank+1] = function(disp) 
            return backSpace(disp)
        end
    end
end

functionBank[#functionBank+1] = function(disp) 
    return doNothing(disp)
end

-- go through every combo 
local uniqueNumbers = {}

for i = 1, #functionBank do
    for j = 1, #functionBank do
        for k = 1, #functionBank do
            local value = 0
            local value1 = functionBank[i](value)
            local value2 = functionBank[j](value1)
            local value3 = functionBank[k](value2)

            --check if unique 
            local isUnique = true
            for _,v in pairs(uniqueNumbers) do
                if v == value3 then
                    isUnique = false
                end
            end
            if isUnique then
                uniqueNumbers[#uniqueNumbers+1] = value3
            end
            -- print('i: '..i..'\tj: '..j..'\tk: '..k)
            -- print('v1: '..value1..'\tv2: '..value2..'\tv3: '..value3)
            -- print('unique number last entry: '..uniqueNumbers[#uniqueNumbers])
            -- local wait = read()
        end
    end
end

local uniqueSum = 0
for i,v in pairs(uniqueNumbers) do
    uniqueSum = uniqueSum + v
end

print('the total sum of all unique numbers is: '..uniqueSum)

-- part 2
local activeBranches = {0}
local uniqueNums = {}

while #activeBranches > 0 do
    local newBranches = {}
    --find next possible values 
    for i,v in ipairs(activeBranches) do
        for j,v2 in ipairs(functionBank) do
            local candidateValue = v2(v)

            --check if already in active branches
            local isUnique = true
            for _,v3 in pairs(activeBranches) do
                if v3 == candidateValue then
                    isUnique = false
                end
            end
            for _,v3 in pairs(uniqueNums) do
                if v == candidateValue then
                    isUnique = false
                end
            end

            if isUnique then
                newBranches[#newBranches+1] = candidateValue
            end
        end
    end

    activeBranches = newBranches
end

local uniqueSum = 0
for i,v in pairs(uniqueNums) do
    uniqueSum = uniqueSum + v
end

print('the total sum of all unique numbers is: '..uniqueSum)