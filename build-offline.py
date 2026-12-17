"""index.html을 아이콘·매니페스트 없이 '파일 하나'로 묶어 ewd-offline.html을 만듦.
이 파일은 서버 없이 기기에 저장해 두고 바로 열 수 있어요.  사용: python3 build-offline.py"""
import base64, pathlib, re
d = pathlib.Path(__file__).parent
s = (d / 'index.html').read_text(encoding='utf-8')
icon = 'data:image/png;base64,' + base64.b64encode((d / 'icon-192.png').read_bytes()).decode()
s = s.replace('<link rel="manifest" href="manifest.webmanifest">\n', '')
s = s.replace('href="icon-192.png"', f'href="{icon}"')
s = s.replace('<title>EW-D 수신기 모니터</title>', f'<title>EW-D 수신기 모니터</title>\n<link rel="icon" href="{icon}">')
assert 'manifest.webmanifest' not in s
s = s.replace('<!DOCTYPE html>\n', '<!DOCTYPE html>\n<!-- 자동 생성 파일: index.html을 고친 뒤 build-offline.py를 다시 실행하세요 -->\n', 1)
(d / 'ewd-offline.html').write_text(s, encoding='utf-8')
print('ewd-offline.html', len(s) // 1024, 'KB')

# claude.ai 미리보기용 (블루투스·오프라인 없이 화면/데모만)
p = s.replace('<!-- 자동 생성 파일', '<!-- 미리보기 자동 생성 파일', 1)
p = p.replace('<title>EW-D 수신기 모니터</title>', '<title>EW-D 수신기 모니터</title>\n<meta name="claude:search" content="무선마이크 수신기 상태를 한눈에 보는 모니터 화면 미리보기. 채널별 주파수, 배터리, RF·AF 레벨과 잠금/활성화 버튼을 카드로 보여 주며 데모 모드로 체험할 수 있어요. 어두운 화면의 무대 음향 대시보드.">', 1)
p = p.replace("<script>\n'use strict';", "<script>window.EWD_PREVIEW = true;</script>\n<script>\n'use strict';", 1)
assert 'EWD_PREVIEW = true' in p
(d / 'ewd-preview.html').write_text(p, encoding='utf-8')
print('ewd-preview.html', len(p) // 1024, 'KB')
