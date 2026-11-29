content = open('main_menu.tscn', 'r').read()

# Remove lbl_judul block
old_lbl = '''[node name="lbl_judul" type="Label" parent="." unique_id=999920]
text = "LAST ESCAPE"
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -150.0
offset_top = -200.0
offset_right = 150.0
offset_bottom = -140.0
grow_horizontal = 2
grow_vertical = 2
horizontal_alignment = 1
vertical_alignment = 1
custom_minimum_size = Vector2(300, 60)

'''
content = content.replace(old_lbl, '')

# Remove btn_kredit block
old_kredit = '''[node name="btn_kredit" type="Button" parent="." unique_id=999921]
texture_filter = 1
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -128.0
offset_top = 30.0
offset_right = 127.5
offset_bottom = 78.0
grow_horizontal = 2
grow_vertical = 2
text = "KREDIT"

'''
content = content.replace(old_kredit, '')

# Fix btn_keluar position
content = content.replace('offset_top = 75.0offset_right = 44.0\n\t\t\toffset_bottom = 108.0', 'offset_top = 45.0\n\t\t\toffset_right = 44.0\n\t\t\toffset_bottom = 78.0')

# Remove kredit connection
content = content.replace('[connection signal="pressed" from="btn_kredit" to="." method="_on_btn_kredit_pressed"]\n', '')

open('main_menu.tscn', 'w').write(content)
print('Done reverting main_menu.tscn')
