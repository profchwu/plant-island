extends SceneTree

var game: Node
var checks := 0
var old_save: String
var existed: bool

func _initialize() -> void:
 run.call_deferred()

func verify(value: bool, message: String) -> void:
 if not value:
  push_error("FAIL: "+message)
  quit(1)
  return
 checks+=1
 print("PASS: "+message)

func click_text(text: String) -> void:
 for node in game.content.get_children():
  if node is Button and node.text==text:
   node.pressed.emit()
   return
 verify(false,"Button exists: "+text)

func run() -> void:
 existed=FileAccess.file_exists("user://plant_island_3d.json")
 if existed:old_save=FileAccess.get_file_as_string("user://plant_island_3d.json")
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.completed=[];game.built=[];game.wood=0;game.quiz_answers=[];game.oral=[];game.finished=false
 game.close_panel()
 verify(game.model.get_child_count()>10,"Blender 3D character imported")
 verify(game.arms[0]!=null and game.legs[1]!=null,"Articulated limbs imported")
 var before: Vector3=game.player.position
 game.key_state[KEY_D]=true
 for i in range(50):await physics_frame
 game.key_state.clear()
 verify(game.player.position.distance_to(before)>.5,"Character moves through physics")
 game.player.position=Vector3(40,.1,0)
 await physics_frame
 await physics_frame
 verify(Vector2(game.player.position.x,game.player.position.z).length()<20.0,"Island boundary prevents falling")
 for index in [8,3,1,7,0,5,2,6,4]:
  game.player.position=game.SPOTS[index]+Vector3(0,.1,1.5)
  game.update_nearest()
  verify(game.nearest==index,"Station reachable: "+str(index))
  game.interact()
  click_text(game.TYPES[(game.ANSWERS[index]+1)%3])
  verify(not game.completed.has(index),"Wrong classification gives no reward")
  click_text(game.TYPES[game.ANSWERS[index]])
  click_text(game.FACTS[game.ANSWERS[index]])
  game.close_panel()
 verify(game.completed.size()==9 and game.wood==9,"All nine stations playable in arbitrary order")
 game.current_station=0
 game.show_function(0)
 click_text(game.FACTS[0])
 verify(game.wood==9,"Repeated station cannot duplicate reward")
 for label in ["苗圃圍籬","香草花圃","觀察小屋"]:
  game.show_base()
  click_text(label+" · 3 木材")
 verify(game.wood==0 and game.built.size()==3,"Three buildings cost exactly nine wood")
 game.show_quiz()
 for index in range(6):
  var q=game.QUIZ[index]
  click_text(q.options[(q.a+1)%3] if index==0 else q.options[q.a])
  click_text("下一步")
 var score=0
 for index in range(6):
  if game.quiz_answers[index]==game.QUIZ[index].a:score+=1
 verify(score==5,"Assessment retains one deliberate incorrect first answer")
 for organ in game.TYPES:click_text("我已試著說明「"+organ+"」")
 click_text("完成我的小島日記")
 verify(game.finished and game.oral.size()==3,"Oral self-check and completion reachable")
 game.save_progress()
 var saved=JSON.parse_string(FileAccess.get_file_as_string("user://plant_island_3d.json"))
 verify(saved.completed.size()==9 and saved.finished,"Progress save contains complete result")
 if existed:
  var f=FileAccess.open("user://plant_island_3d.json",FileAccess.WRITE);f.store_string(old_save)
 else:
  var f=FileAccess.open("user://plant_island_3d.json",FileAccess.WRITE);f.store_string(JSON.stringify({"version":1,"completed":[],"built":[],"wood":0,"quiz":[],"oral":[],"finished":false}))
 print("ALL %d GODOT INTEGRATION CHECKS PASSED"%checks)
 quit(0)
