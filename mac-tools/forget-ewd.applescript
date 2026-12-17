-- EW-D 연결 정리
-- 맥 시스템 설정 > Bluetooth에서 "연결 안 됨" 상태인 EWD 수신기를 모두 "기기 지우기" 합니다.
-- (지금 연결돼 있는 수신기, 마우스·키보드·이어폰은 건드리지 않음)
-- 만들기: osacompile -o "$HOME/Desktop/EW-D 연결 정리.app" forget-ewd.applescript
-- 웹 앱 버튼(ewdfix://run)으로 열려면 Info.plist에 CFBundleURLTypes ewdfix 추가 후 codesign -f -s - , lsregister -f
-- 처음 한 번: 시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용 에서 'EW-D 연결 정리' 켜기

property lastErr : ""

on findList()
	try
		tell application "System Events" to tell process "System Settings"
			repeat with w in windows
				try
					set g to group 2 of scroll area 1 of group 1 of group 2 of splitter group 1 of group 1 of w
					if (count of buttons of g) > 0 then return g
				end try
			end repeat
		end tell
	on error e number n
		set lastErr to (n as text) & " " & e
	end try
	return missing value
end findList

on isIdleStatus(s)
	return (s is "연결 안 됨" or s is "Not Connected" or s is "연결되지 않음")
end isIdleStatus

-- 다음에 지울 수신기: {이름, 버튼} 또는 missing value
on nextTarget(g, skipNames)
	tell application "System Events"
		set texts to static texts of g
		set btns to buttons of g
		set n to count of texts
		repeat with i from 1 to n - 1
			set v to (value of item i of texts) as text
			if v starts with "EWD" and (skipNames does not contain v) then
				set stat to (value of item (i + 1) of texts) as text
				if my isIdleStatus(stat) then
					set pT to position of item i of texts
					set yT to item 2 of pT
					set best to missing value
					set bestD to 100000
					repeat with b in btns
						set pB to position of b
						set yB to item 2 of pB
						set d to yB - yT
						if d < 0 then set d to -d
						if d < bestD then
							set bestD to d
							set best to contents of b
						end if
					end repeat
					if best is not missing value and bestD < 40 then return {v, best}
				end if
			end if
		end repeat
	end tell
	return missing value
end nextTarget

on logLine(t)
	try
		do shell script "echo " & quoted form of (t as text) & " >> /tmp/ewd-forget.log"
	end try
end logLine

on open location u
	run
end open location

on run
	my logLine("start")
	do shell script "open 'x-apple.systempreferences:com.apple.preferences.Bluetooth'"
	set g to missing value
	repeat 20 times
		delay 0.5
		set g to my findList()
		if g is not missing value then exit repeat
	end repeat
	my logLine("list=" & (g is not missing value) & " err=" & lastErr)
	if g is missing value then
		set r to display dialog "처음 한 번만 권한이 필요해요." & return & return & "1) '설정 열기'를 누르면 [손쉬운 사용] 화면이 열려요." & return & "2) 목록에서 'EW-D 연결 정리'를 켜 주세요. (없으면 + 눌러 바탕화면의 'EW-D 연결 정리' 추가)" & return & "3) 그다음 이 앱을 다시 더블클릭하세요." & return & return & "(" & lastErr & ")" buttons {"닫기", "설정 열기"} default button 2 with title "EW-D 연결 정리"
		if button returned of r is "설정 열기" then do shell script "open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility'"
		return
	end if
	delay 1
	set removed to {}
	set skipped to {}
	repeat 12 times
		set g to my findList()
		if g is missing value then exit repeat
		set t to my nextTarget(g, skipped)
		if t is missing value then exit repeat
		set nm to item 1 of t
		set ok to false
		tell application "System Events" to tell process "System Settings"
			click (item 2 of t)
			delay 1.2
			try
				set sh to sheet 1 of window 1
				-- 정보 창이 정말 그 수신기인지 확인
				set shownName to ""
				try
					set shownName to (value of static text 2 of group 1 of scroll area 1 of group 1 of sh) as text
				end try
				if shownName is nm then
					click button 1 of group 1 of sh
					delay 1
					set inner to sheet 1 of sh
					repeat with b in (every button of inner)
						set dsc to (description of b) as text
						if dsc is "기기 지우기" or dsc is "Forget Device" then
							click b
							set ok to true
							exit repeat
						end if
					end repeat
					if not ok then
						try
							click button "취소" of inner
						end try
					end if
				else
					try
						click button 2 of group 1 of sh
					end try
				end if
			end try
			delay 1.5
		end tell
		if ok then
			set end of removed to nm
		else
			set end of skipped to nm
		end if
	end repeat
	my logLine("removed=" & (count of removed) & " skipped=" & (count of skipped))
	tell application "System Settings" to quit
	set AppleScript's text item delimiters to ", "
	if (count of removed) is 0 then
		set msg to "지울 EW-D 수신기가 없어요. (연결 안 된 EWD 수신기만 지워요)"
	else
		set msg to ((count of removed) as text) & "대 정리했어요: " & (removed as text) & return & return & "EW-D 앱이 잠시 뒤 자동으로 다시 연결해요. (안 되면 앱의 + 수신기로 다시 선택)"
	end if
	if (count of skipped) > 0 then set msg to msg & return & "못 지운 수신기: " & (skipped as text)
	display dialog (msg as text) buttons {"확인"} default button 1 with title "EW-D 연결 정리" giving up after 20
end run
