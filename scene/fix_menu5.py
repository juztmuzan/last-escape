content = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').read()
# Replace any line that has offset_right with wrong indentation
import re
content = re.sub(r'\t+offset_right = 44\.0', '\t\toffset_right = 44.0', content)
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').write(content)
print('Fixed offset_right indentation with regex')
