local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/RivalsPegasus123/pegasus_key/refs/heads/main/Pegasus_Hub_7_3_9_2_5-v5%20(2).lua"
local CACHE_FOLDER = "PegasusHubConfigs"
local CACHE_FILE = CACHE_FOLDER .. "/Pegasus_Hub_7_3_9_2_5-v5_cached.lua"

local function loadPegasusMainScript()
	local code = nil

	-- 1. リモートから最新スクリプトを取得（キャッシュバスター付き）
	local sep = MAIN_SCRIPT_URL:find("?", 1, true) and "&" or "?"
	local requestUrl = MAIN_SCRIPT_URL .. sep .. "_t=" .. tostring(os.time())

	local okHttp, body = pcall(function()
		return game:HttpGet(requestUrl, true)
	end)
	if not okHttp or type(body) ~= "string" then
		okHttp, body = pcall(function()
			return game:HttpGet(requestUrl)
		end)
	end

	local isValidLua = okHttp
		and type(body) == "string"
		and #body > 50
		and not body:match("^%s*<!DOCTYPE")
		and not body:match("^%s*<html")

	if isValidLua then
		code = body
		if type(writefile) == "function" then
			pcall(function()
				if type(isfolder) == "function" and type(makefolder) == "function" then
					if not isfolder(CACHE_FOLDER) then
						makefolder(CACHE_FOLDER)
					end
				end
				writefile(CACHE_FILE, code)
			end)
		end
	elseif type(isfile) == "function" and type(readfile) == "function" then
		-- 2. オフライン/通信失敗時はローカルキャッシュへフォールバック
		local okFile, cached = pcall(function()
			if isfile(CACHE_FILE) then
				return readfile(CACHE_FILE)
			end
			return nil
		end)
		if okFile and type(cached) == "string" and #cached > 50 then
			code = cached
			warn("[Pegasus Loader] Using cached script fallback.")
		end
	end

	if not code then
		warn("[Pegasus Loader] Failed to fetch script from remote URL.")
		return false
	end

	-- 3. コンパイル＆実行
	local loader = (type(loadstring) == "function" and loadstring) or load
	local fn, compileErr = loader(code, "@Pegasus_Hub_Main")
	if not fn then
		warn("[Pegasus Loader] Compile error: " .. tostring(compileErr))
		return false
	end

	local okRun, runErr = pcall(fn)
	if not okRun then
		warn("[Pegasus Loader] Runtime error: " .. tostring(runErr))
		return false
	end

	return true
end

loadPegasusMainScript()
