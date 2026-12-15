-- Read input file
local file = assert(io.open("AdventOfCode2026/day5Input.txt", "r"))
local rawData = {}

while true do
    local line = file:read("*l")

    if line == nil then
        break
    end

    rawData[#rawData+1] = line
end

file:close()

rawData = rawData[1]
local maxLimit = 10000

--functions
local function addDigit(disp, A)
    -- [A]
    --adds digit to end of current display
    --print(disp)
    --print(A)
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
        digits[#digits+1] = math.tointeger(disp % (8^currentDigit)/(8^(currentDigit-1)))
        disp = disp - digits[#digits]*(8^(currentDigit-1))

        -- print('\t\t digits[end]: '..digits[#digits]..'\n\t\tdigit: '..currentDigit)
        -- print('\t\t disp: '..disp)
        -- local wait=io.read()

        currentDigit = currentDigit + 1
    end

    -- for i,v in ipairs(digits) do
    --     print(v)
    -- end

    local digitsRightWay = {} --starts with largest digit
    --print(#digits)
    for i = #digits, 1, -1 do
        digitsRightWay[#digitsRightWay+1] = tostring(math.tointeger(digits[i]))
        --print('string is: '..tostring(digits[i]))
    end
    
    --print(table.concat(digitsRightWay))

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

-- part 2
local activeBranches = {0}
local uniqueNums = {}

local file = assert(io.open("AdventOfCode2026/day5Output.txt", "w"))



while #activeBranches > 0 do
    local newBranches = {}
    --find next possible values 
    for i,v in ipairs(activeBranches) do
        for j,v2 in ipairs(functionBank) do
            local candidateValue = v2(v)

            if candidateValue == nil then
                print('candidateValue is nil for input: ')
                print(v)
                print('function value is '..j)

                local wait = io.read()
            end

            --check if already in active branches
            local isUnique = true
            for _,v3 in pairs(activeBranches) do
                if v3 == candidateValue then
                    isUnique = false
                end
            end
            for _,v3 in pairs(uniqueNums) do
                if v3 == candidateValue then
                    isUnique = false
                end
            end

            if isUnique then
                newBranches[#newBranches+1] = candidateValue
                uniqueNums[#uniqueNums+1] = candidateValue
                --print('adding new branch value: '..candidateValue..' for function '..j)
            end
        end

        
    end

    activeBranches = newBranches

    -- for i,v in ipairs(newBranches) do
    --     print(v)
    -- end

    if #uniqueNums > 10000 then
        break
    end

    print('active branches: '..#activeBranches)
    print('unique nums: '..#uniqueNums)

    file:write(table.concat(uniqueNums, ", "))
    file:write('\n')

    --local wait = io.read()
end
file:close()

local uniqueSum = 0
for i,v in pairs(uniqueNums) do
    uniqueSum = uniqueSum + v
end

print('the total sum of all unique numbers is: '..uniqueSum)