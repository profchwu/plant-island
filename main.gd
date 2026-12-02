extends Node3D

const SAVE_PATH = "user://plant_island_3d.json"
const FACTS = ["吸收水分與礦物質，並固定植物。", "支撐植物，運輸水分、礦物質與養分。", "主要進行光合作用，利用光製造養分。"]
const TYPES = ["根", "莖", "葉"]
const SPOTS = [Vector3(-10,0,7),Vector3(-1,0,12),Vector3(10,0,7),Vector3(-12,0,0),Vector3(0,0,6),Vector3(12,0,0),Vector3(-7,0,-11),Vector3(0,0,-12),Vector3(8,0,-10)]
const NAMES = ["向日葵觀察站", "薄荷觀察站", "竹林觀察站", "青蔥觀察站", "田邊觀察站", "林間觀察站", "幼苗觀察站", "花園觀察站", "棚架觀察站"]
const ANSWERS = [0,2,1,0,2,1,0,2,1]
const HINTS = ["基部向四周分枝，能看見細小的根。", "表面扁平，有葉脈。", "有一節一節的構造，能長出枝葉。", "許多細絲從植株基部長出。", "雖然形狀不同，表面仍扁平且有葉脈。", "有節與芽，沿著主軸向上生長。", "較粗的主根向外長出側根。", "寬大的葉片朝向光線。", "直立的主軸支撐著上方枝葉。"]
const QUIZ = [
 {"q":"新發現的部位扁平、有葉脈，應分為哪一類？","options":["根","莖","葉"],"a":2,"why":"葉片通常扁平，可觀察到葉脈；形狀不一定相同。"},
 {"q":"哪個器官主要支撐植物並運輸物質？","options":["根","莖","葉"],"a":1,"why":FACTS[1]},
 {"q":"基部長出許多細絲，沒有節或葉片，應分為哪一類？","options":["根","莖","葉"],"a":0,"why":"這些細絲是根；根不一定都有粗大的主根。"},
 {"q":"根的主要功能是什麼？","options":[FACTS[2],FACTS[0],"產生花粉。"],"a":1,"why":FACTS[0]},
 {"q":"褐色枝條上有節與芽，應分為哪一類？","options":["根","莖","葉"],"a":1,"why":"木質枝條也是莖，不能只用顏色分類。"},
 {"q":"葉片主要如何幫助植物？","options":["從土壤吸收礦物質。","把植物固定在土壤裡。",FACTS[2]],"a":2,"why":FACTS[2]}
]
var completed: Array = []
var built: Array = []
var wood := 0
var quiz_answers: Array = []
var oral: Array = []
var finished := false
var player: CharacterBody3D
var model: Node3D
var camera: Camera3D
var arms: Array = []
var legs: Array = []
var labels: Array = []
var rings: Array = []
var building_nodes: Array = []
var ui: CanvasLayer
var hud: Label
var prompt: Label
var panel: PanelContainer
var content: VBoxContainer
var feedback_label: Label
var interaction: Button
var touch_dir := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := 0.64
var camera_distance := 12.0
var moving_time := 0.0
var nearest := -1
var current_station := -1
var audio_enabled := false
var sound: AudioStreamPlayer
var ready_for_play := false
var hud_timer := 0.0
var font: Font
var key_state := {}

func _ready() -> void:
 var font_variant = FontVariation.new()
 font_variant.base_font = load("res://assets/NotoSansTC.ttf")
 font_variant.variation_embolden = 0.45
 font = font_variant
 load_progress()
 build_world()
 build_player()
 build_ui()
 update_world()
 show_welcome()
 print("PLANT_ISLAND_READY: 3D world, character, nine stations")

func material(color: Color) -> StandardMaterial3D:
 var m = StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.85
 return m

func build_world() -> void:
 var environment = WorldEnvironment.new()
 var env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color("b8d6d0")
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("f5e4bb")
 env.ambient_light_energy = 0.25
 env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
 environment.environment = env
 add_child(environment)
 var sun = DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-55,-30,0)
 sun.light_color = Color("fff1d4")
 sun.light_energy = 0.65
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 70
 add_child(sun)
 var world = load("res://assets/island.glb").instantiate()
 add_child(world)
 var ocean = MeshInstance3D.new()
 var ocean_mesh = PlaneMesh.new()
 ocean_mesh.size = Vector2(220,220)
 ocean.mesh = ocean_mesh
 ocean.material_override = material(Color("6ba9a5"))
 ocean.position.y = -0.75
 add_child(ocean)
 var floor_body = StaticBody3D.new()
 var col = CollisionShape3D.new()
 var cylinder = CylinderShape3D.new()
 cylinder.radius = 21.5
 cylinder.height = 1
 col.shape = cylinder
 col.position.y = -0.5
 floor_body.add_child(col)
 add_child(floor_body)
 # Physical pond boundary; the player can walk around the pond, not through it.
 obstacle(Vector3(-9,0, -6),Vector3(5.0,0.8,3.6))
 obstacle(Vector3(0,0,-2),Vector3(3.4,2.2,1.3))
 for i in range(SPOTS.size()):
  var label = Label3D.new()
  label.text = NAMES[i]
  label.font = font
  label.font_size = 40
  label.pixel_size = 0.009
  label.position = SPOTS[i] + Vector3(0,2.5,0)
  label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
  label.outline_size = 8
  label.outline_modulate = Color("314730")
  label.modulate = Color("fff4ce")
  label.no_depth_test = false
  add_child(label)
  labels.append(label)
  var ring = MeshInstance3D.new()
  var torus = TorusMesh.new()
  torus.inner_radius = 1.6
  torus.outer_radius = 1.67
  torus.rings = 24
  torus.ring_segments = 6
  ring.mesh = torus
  ring.position = SPOTS[i] + Vector3(0,0.12,0)
  ring.material_override = material(Color("efd37b"))
  add_child(ring)
  rings.append(ring)
 var base_label = Label3D.new()
 base_label.text = "小島基地 · 建造／挑戰"
 base_label.font = font
 base_label.font_size = 44
 base_label.pixel_size = 0.009
 base_label.position = Vector3(0,3.2,-2)
 base_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 base_label.outline_size = 8
 base_label.outline_modulate = Color("314730")
 add_child(base_label)
 var files = ["fence","garden","cabin"]
 var positions = [Vector3(-4,0,-3),Vector3(4,0,-3),Vector3(4,0,-7)]
 for i in range(3):
  var b = load("res://assets/"+files[i]+".glb").instantiate()
  b.position = positions[i]
  b.visible = false
  add_child(b)
  building_nodes.append(b)

func obstacle(pos: Vector3, size: Vector3) -> void:
 var b = StaticBody3D.new()
 var c = CollisionShape3D.new()
 var shape = BoxShape3D.new()
 shape.size = size
 c.shape = shape
 c.position.y = size.y / 2
 b.position = pos
 b.add_child(c)
 add_child(b)

func build_player() -> void:
 player = CharacterBody3D.new()
 player.position = Vector3(0,0.1,9)
 var shape = CollisionShape3D.new()
 var capsule = CapsuleShape3D.new()
 capsule.radius = 0.3
 capsule.height = 1.8
 shape.shape = capsule
 shape.position.y = 0.9
 player.add_child(shape)
 model = load("res://assets/explorer.glb").instantiate()
 player.add_child(model)
 add_child(player)
 for n in ["ArmL","ArmR"]:
  arms.append(model.find_child(n,true,false))
 for n in ["LegL","LegR"]:
  legs.append(model.find_child(n,true,false))
 camera = Camera3D.new()
 camera.fov = 55
 camera.far = 180
 camera.current = true
 add_child(camera)
 update_camera(1.0)

func panel_style(bg: Color) -> StyleBoxFlat:
 var style = StyleBoxFlat.new()
 style.bg_color = bg
 style.corner_radius_top_left = 18
 style.corner_radius_top_right = 18
 style.corner_radius_bottom_left = 18
 style.corner_radius_bottom_right = 18
 style.content_margin_left = 20
 style.content_margin_right = 20
 style.content_margin_top = 16
 style.content_margin_bottom = 16
 return style

func make_label(text: String, size: int = 22) -> Label:
 var l = Label.new()
 l.text = text
 l.add_theme_font_override("font",font)
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",Color("344d38"))
 l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 return l

func make_button(text: String, callback: Callable) -> Button:
 var b = Button.new()
 b.text = text
 b.custom_minimum_size.y = 48
 b.add_theme_font_override("font",font)
 b.add_theme_font_size_override("font_size",20)
 b.add_theme_color_override("font_color",Color("344d38"))
 b.add_theme_color_override("font_hover_color",Color("243b29"))
 b.add_theme_color_override("font_pressed_color",Color("ffffff"))
 b.add_theme_stylebox_override("normal",panel_style(Color("ebe9d6")))
 b.add_theme_stylebox_override("hover",panel_style(Color("dce8c7")))
 b.add_theme_stylebox_override("pressed",panel_style(Color("71885c")))
 b.pressed.connect(callback)
 return b

func build_ui() -> void:
 ui = CanvasLayer.new()
 add_child(ui)
 var top = PanelContainer.new()
 top.position = Vector2(24,20)
 top.size = Vector2(520,95)
 top.add_theme_stylebox_override("panel",panel_style(Color(1,.98,.91,.94)))
 ui.add_child(top)
 hud = make_label("",21)
 top.add_child(hud)
 var journal = make_button("觀察手冊",show_journal)
 journal.position = Vector2(1010,24)
 journal.size = Vector2(230,48)
 ui.add_child(journal)
 var audio_button = make_button("音效：關",func():
  audio_enabled = not audio_enabled
  var btn = ui.get_node("AudioButton") as Button
  btn.text = "音效：開" if audio_enabled else "音效：關"
  play_chime())
 audio_button.name = "AudioButton"
 audio_button.position = Vector2(1010,82)
 audio_button.size = Vector2(230,48)
 ui.add_child(audio_button)
 prompt = make_label("WASD／方向鍵移動 · E 調查 · 滑鼠右鍵拖曳鏡頭 · 滾輪縮放",18)
 prompt.position = Vector2(290,610)
 prompt.size = Vector2(700,35)
 prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 prompt.add_theme_color_override("font_color",Color("fff9dd"))
 prompt.add_theme_color_override("font_shadow_color",Color("263f31"))
 prompt.add_theme_constant_override("shadow_offset_x",2)
 prompt.add_theme_constant_override("shadow_offset_y",2)
 ui.add_child(prompt)
 interaction = make_button("靠近植物調查",interact)
 interaction.position = Vector2(440,650)
 interaction.size = Vector2(400,50)
 ui.add_child(interaction)
 for data in [["↑",Vector2(0,-1),Vector2(94,560)],["↓",Vector2(0,1),Vector2(94,625)],["←",Vector2(-1,0),Vector2(28,625)],["→",Vector2(1,0),Vector2(160,625)]]:
  var b = make_button(data[0],func(): pass)
  b.position = data[2]
  b.size = Vector2(60,60)
  var d: Vector2 = data[1]
  b.button_down.connect(func(): touch_dir=d)
  b.button_up.connect(func(): touch_dir=Vector2.ZERO)
  ui.add_child(b)
 for data in [["鏡頭左",-1,Vector2(1030,620)],["鏡頭右",1,Vector2(1140,620)]]:
  var step: int = data[1]
  var b = make_button(data[0],func(): camera_yaw += step*0.4)
  b.position = data[2]
  b.size = Vector2(104,50)
  ui.add_child(b)
 panel = PanelContainer.new()
 panel.position = Vector2(300,80)
 panel.size = Vector2(680,560)
 panel.add_theme_stylebox_override("panel",panel_style(Color("fffae9")))
 var scroll = ScrollContainer.new()
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 panel.add_child(scroll)
 content = VBoxContainer.new()
 content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",12)
 scroll.add_child(content)
 ui.add_child(panel)
 sound = AudioStreamPlayer.new()
 add_child(sound)

func clear_panel(title: String) -> void:
 for child_node in content.get_children():
  content.remove_child(child_node)
  child_node.queue_free()
 panel.show()
 touch_dir = Vector2.ZERO
 key_state.clear()
 content.add_child(make_label(title,30))
 feedback_label = null

func close_panel() -> void:
 panel.hide()
 ready_for_play = true
 current_station = -1
 update_world()

func show_welcome() -> void:
 clear_panel("小島苗圃 · 3D 植物探索")
 content.add_child(make_label("帶上放大鏡，走進你的植物小島。",24))
 content.add_child(make_label("自由探索九個調查點，觀察根、莖、葉的特徵，說出它們的功能。每完成一次調查，獲得 1 木材；回到中央基地建造家園。",21))
 content.add_child(make_label("移動：WASD／方向鍵／畫面方向按鈕\n鏡頭：按住滑鼠右鍵拖曳、滾輪縮放\n調查：靠近植物後按 E，或點下方按鈕",20))
 content.add_child(make_label("約 10–15 分鐘，沒有倒數壓力。\n完成九站後，回基地進行新例子挑戰與口語自我檢核。",18))
 content.add_child(make_button("繼續探索" if completed.size()>0 else "開始我的探索",close_panel))

func _input(event: InputEvent) -> void:
 if event is InputEventKey:
  key_state[event.physical_keycode] = event.pressed
  if event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE and panel.visible:
   close_panel()
  if event.pressed and not event.echo and event.physical_keycode == KEY_E and not panel.visible:
   interact()
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not panel.visible:
  camera_yaw -= event.relative.x*0.007
  camera_pitch = clampf(camera_pitch+event.relative.y*0.004,0.28,1.15)
 if event is InputEventMouseButton and event.pressed and not panel.visible:
  if event.button_index == MOUSE_BUTTON_WHEEL_UP: camera_distance=clampf(camera_distance-1,5,20)
  if event.button_index == MOUSE_BUTTON_WHEEL_DOWN: camera_distance=clampf(camera_distance+1,5,20)

func down(code: int) -> bool:
 return key_state.get(code,false)

func _physics_process(delta: float) -> void:
 if not is_instance_valid(player): return
 var direction = Vector2.ZERO
 if ready_for_play and not panel.visible:
  direction.x = float(down(KEY_D) or down(KEY_RIGHT))-float(down(KEY_A) or down(KEY_LEFT))
  direction.y = float(down(KEY_S) or down(KEY_DOWN))-float(down(KEY_W) or down(KEY_UP))
  direction += touch_dir
  direction = direction.limit_length()
 var forward = Vector3(sin(camera_yaw),0,cos(camera_yaw))
 var right = Vector3(cos(camera_yaw),0,-sin(camera_yaw))
 var motion = right*direction.x+forward*direction.y
 player.velocity.x = move_toward(player.velocity.x,motion.x*4.5,delta*22)
 player.velocity.z = move_toward(player.velocity.z,motion.z*4.5,delta*22)
 if not player.is_on_floor(): player.velocity.y -= 18*delta
 else: player.velocity.y = -0.1
 player.move_and_slide()
 var flat = Vector2(player.position.x,player.position.z)
 if flat.length()>19.8:
  flat=flat.normalized()*19.8
  player.position.x=flat.x
  player.position.z=flat.y
 if motion.length()>0.1:
  model.rotation.y = lerp_angle(model.rotation.y,atan2(motion.x,motion.z),delta*12)
  moving_time+=delta*9
 var swing = sin(moving_time)*0.55 if motion.length()>0.1 else 0.0
 for i in range(2):
  if arms[i]: arms[i].rotation.x = lerpf(arms[i].rotation.x,swing*(1 if i==0 else -1),delta*14)
  if legs[i]: legs[i].rotation.x = lerpf(legs[i].rotation.x,swing*(-1 if i==0 else 1),delta*14)
 update_camera(delta)
 hud_timer+=delta
 if hud_timer>.18:
  hud_timer=0
  update_nearest()

func update_camera(delta: float) -> void:
 var focus = player.position+Vector3(0,1.1,0)
 var offset = Vector3(sin(camera_yaw)*cos(camera_pitch),sin(camera_pitch),cos(camera_yaw)*cos(camera_pitch))*camera_distance
 camera.position = camera.position.lerp(focus+offset,minf(delta*8,1))
 camera.look_at(focus)

func update_nearest() -> void:
 nearest=-1
 var closest=3.1
 for i in range(SPOTS.size()):
  var d=player.position.distance_to(SPOTS[i])
  if d<closest:
   closest=d
   nearest=i
 var base_distance=player.position.distance_to(Vector3(0,0,0))
 if base_distance<3.2 and base_distance<closest: nearest=9
 interaction.disabled=nearest<0 or panel.visible
 interaction.text="E · 進入基地／建造家園" if nearest==9 else ("E · 觀察 "+NAMES[nearest] if nearest>=0 else "靠近植物後調查")
 if not panel.visible:
  prompt.text="自由選擇調查順序 · 右鍵轉動鏡頭 · 滾輪縮放" if nearest<0 else ("中央基地：打造家園，分享發現" if nearest==9 else HINTS[nearest])

func interact() -> void:
 if panel.visible: return
 if nearest==9: show_base()
 elif nearest>=0:
  current_station=nearest
  if completed.has(current_station): show_observation(current_station)
  else: show_classification()

func show_classification() -> void:
 var i=current_station
 clear_panel("調查："+NAMES[i])
 content.add_child(make_label("觀察線索",18))
 content.add_child(make_label(HINTS[i],24))
 content.add_child(make_label("這是植物的哪一種器官？",22))
 for j in range(3):
  var choice=j
  content.add_child(make_button(TYPES[j],func():
   if choice==ANSWERS[i]: play_chime();show_function(i)
   else: feedback_label.text="再觀察一次："+HINTS[i]))
 feedback_label=make_label("判斷構造，不只看顏色或地上／地下。",18)
 content.add_child(feedback_label)
 content.add_child(make_button("稍後再來，返回探索",close_panel))

func show_function(i: int) -> void:
 clear_panel("分類正確！這是「"+TYPES[ANSWERS[i]]+"」。")
 content.add_child(make_label("它主要幫植物做什麼？",24))
 for j in [2,0,1]:
  var choice=j
  content.add_child(make_button(FACTS[j],func():
   if choice==ANSWERS[i]:
    if not completed.has(i):
     completed.append(i)
     wood+=1
     save_progress()
     update_world()
    play_chime()
    show_observation(i,true)
   else: feedback_label.text="想一想「"+TYPES[ANSWERS[i]]+"」的工作，再選一次。"))
 feedback_label=make_label("答錯不扣分，慢慢思考。",18)
 content.add_child(feedback_label)
 content.add_child(make_button("返回探索",close_panel))

func show_observation(i: int, reward: bool=false) -> void:
 clear_panel("發現已記錄 · "+NAMES[i])
 content.add_child(make_label("木材 +1" if reward else "已觀察過，不重複發放木材。",24))
 content.add_child(make_label("器官分類："+TYPES[ANSWERS[i]]+"\n主要功能："+FACTS[ANSWERS[i]],24))
 content.add_child(make_label(HINTS[i],20))
 content.add_child(make_label("已完成 %d / 9 個調查點。\n%s"%[completed.size(),"回到中央基地，準備分享你的發現！" if completed.size()==9 else "你可以自由選擇下一個調查點，也可以先回基地建造。"],20))
 content.add_child(make_button("收進手冊，繼續探索",close_panel))

func show_base() -> void:
 clear_panel("歡迎回到小島基地")
 content.add_child(make_label("木材 %d · 調查 %d / 9"%[wood,completed.size()],24))
 var names=["苗圃圍籬","香草花圃","觀察小屋"]
 for i in range(3):
  var index=i
  var b=make_button(names[i]+(" · 已完成" if built.has(i) else " · 3 木材"),func():
   if wood>=3 and not built.has(index):
    wood-=3
    built.append(index)
    save_progress()
    play_chime()
    update_world()
    show_base())
  b.disabled=wood<3 or built.has(i)
  content.add_child(b)
 if completed.size()==9:
  content.add_child(make_button("查看學習成果" if finished else "開始／繼續新例子挑戰",show_quiz))
 else: content.add_child(make_label("完成九站調查後，可在基地進行六題新例子挑戰。",18))
 content.add_child(make_button("返回島嶼",close_panel))

func show_quiz() -> void:
 if finished: show_results();return
 if quiz_answers.size()>=6: show_oral();return
 var index=quiz_answers.size()
 var q=QUIZ[index]
 clear_panel("新例子挑戰 %d / 6"%(index+1))
 content.add_child(make_label(q.q,24))
 content.add_child(make_label("這裡會記錄第一次作答；答錯後可以查看訂正。",18))
 for i in range(q.options.size()):
  var choice=i
  content.add_child(make_button(q.options[i],func():
   if quiz_answers.size()!=index:return
   quiz_answers.append(choice)
   save_progress()
   clear_panel("答對了！" if choice==q.a else "一起看看這個發現")
   content.add_child(make_label("正確答案："+q.options[q.a],24))
   content.add_child(make_label(q.why,22))
   content.add_child(make_button("下一步",show_quiz))))

func show_oral() -> void:
 clear_panel("用自己的話，說說植物的工作")
 content.add_child(make_label("向老師、同學或自己說明根、莖、葉的主要功能。這是自我檢核，程式不會自動判定口語能力。",20))
 for i in range(3):
  var index=i
  content.add_child(make_label(TYPES[i]+"："+FACTS[i],20))
  var b=make_button("✓ 已試著說明" if oral.has(i) else "我已試著說明「"+TYPES[i]+"」",func():
   if not oral.has(index):oral.append(index)
   save_progress()
   show_oral())
  b.disabled=oral.has(i)
  content.add_child(b)
 var finish=make_button("完成我的小島日記",func():finished=true;save_progress();show_results())
 finish.disabled=oral.size()<3
 content.add_child(finish)

func show_results() -> void:
 var score=0
 for i in range(quiz_answers.size()):
  if quiz_answers[i]==QUIZ[i].a:score+=1
 clear_panel("小島觀察員，今天辛苦了！")
 content.add_child(make_label("新例子挑戰：%d / 6\n植物調查：%d / 9\n家園建造：%d / 3"%[score,completed.size(),built.size()],27))
 content.add_child(make_label("你已經探索了根、莖、葉的祕密。可以繼續散步，回基地完成建造。口語學習成果請老師或同學聆聽確認。",20))
 content.add_child(make_button("下載學習紀錄",download_record))
 content.add_child(make_button("查看訂正與功能重點",show_review))
 content.add_child(make_button("繼續探索小島",close_panel))

func show_review() -> void:
 clear_panel("新例子挑戰紀錄")
 for i in range(quiz_answers.size()):
  content.add_child(make_label(("✓ " if quiz_answers[i]==QUIZ[i].a else "再練習 · ")+QUIZ[i].q,20))
  content.add_child(make_label(QUIZ[i].why,18))
 content.add_child(make_button("回到成果",show_results))

func show_journal() -> void:
 clear_panel("我的植物觀察手冊")
 content.add_child(make_label("已發現 %d / 9 個調查點。\nWASD／方向鍵移動，E 調查。右鍵拖曳鏡頭，滾輪縮放。中央棚架是建造基地。"%completed.size(),20))
 for i in completed:
  content.add_child(make_label(NAMES[int(i)]+" · "+TYPES[ANSWERS[int(i)]],22))
  content.add_child(make_label(FACTS[ANSWERS[int(i)]],18))
 content.add_child(make_button("返回探索",close_panel))
 content.add_child(make_button("重新開始這座小島",func():
  clear_panel("確定重新開始？")
  content.add_child(make_label("這會清除這台裝置上的進度、建造與挑戰紀錄。",20))
  content.add_child(make_button("取消",show_journal))
  content.add_child(make_button("清除進度，重新開始",func():
   completed=[];built=[];wood=0;quiz_answers=[];oral=[];finished=false
   player.position=Vector3(0,.1,9)
   save_progress();update_world();show_welcome()))))

func update_world() -> void:
 if not is_instance_valid(hud):return
 hud.text="小島苗圃 · 3D 植物探索\n調查 %d / 9    木材 %d    家園 %d / 3"%[completed.size(),wood,built.size()]
 for i in range(9):
  labels[i].text=("✓ " if completed.has(i) else "⌕ ")+NAMES[i]
  rings[i].material_override=material(Color("97b978") if completed.has(i) else Color("efd37b"))
 for i in range(3):building_nodes[i].visible=built.has(i)

func save_progress() -> void:
 var file=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
 if file:
  file.store_string(JSON.stringify({"version":1,"completed":completed,"built":built,"wood":wood,"quiz":quiz_answers,"oral":oral,"finished":finished}))

func load_progress() -> void:
 if not FileAccess.file_exists(SAVE_PATH):return
 var data=JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
 if not data is Dictionary or data.get("version")!=1:return
 for value in data.get("completed",[]):
  if int(value)>=0 and int(value)<9 and not completed.has(int(value)):completed.append(int(value))
 for value in data.get("built",[]):
  if int(value)>=0 and int(value)<3 and not built.has(int(value)):built.append(int(value))
 wood=maxi(0,completed.size()-built.size()*3)
 for value in data.get("quiz",[]):
  if quiz_answers.size()<6 and int(value)>=0 and int(value)<3:quiz_answers.append(int(value))
 for value in data.get("oral",[]):
  if int(value)>=0 and int(value)<3 and not oral.has(int(value)):oral.append(int(value))
 finished=bool(data.get("finished",false)) and quiz_answers.size()==6 and oral.size()==3

func download_record() -> void:
 var record={"game":"小島苗圃 3D","completed":completed,"built":built,"quiz_answers":quiz_answers,"oral_self_check":oral,"note":"口語為自我檢核，需另由教師聆聽確認。"}
 if OS.has_feature("web"):
  var code="(()=>{const b=new Blob([JSON.stringify(%s,null,2)],{type:'application/json'});const u=URL.createObjectURL(b);const a=document.createElement('a');a.href=u;a.download='plant-island-3d-learning.json';a.click();setTimeout(()=>URL.revokeObjectURL(u),1000);})()"%JSON.stringify(record)
  JavaScriptBridge.eval(code)
 else:
  var f=FileAccess.open("user://learning-record.json",FileAccess.WRITE)
  if f:f.store_string(JSON.stringify(record,"  "))
  OS.shell_open(ProjectSettings.globalize_path("user://"))

func play_chime() -> void:
 if not audio_enabled:return
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=22050
 var bytes=PackedByteArray()
 bytes.resize(13230)
 for i in range(6615):
  var sample=int(sin(float(i)/22050.0*TAU*660.0)*5000.0*(1.0-float(i)/6615.0))
  bytes.encode_s16(i*2,sample)
 stream.data=bytes
 sound.stream=stream
 sound.play()



