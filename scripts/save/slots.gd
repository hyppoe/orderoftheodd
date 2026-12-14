extends RefCounted
const Codec = preload("res://scripts/save/codec.gd")
const VERSION = 1
const MAGIC = "ODD1"
const LIMIT = 8*1024*1024
const COUNT = 3
var directory := "user://keeps"

func path(slot: int,suffix := ".odd") -> String:
	return directory+"/slot-%d%s" % [slot+1,suffix]

func checksum(bytes: PackedByteArray) -> PackedByteArray:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(bytes)
	return hashing.finish()

func read_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):return {"status":"empty"}
	var file := FileAccess.open(file_path,FileAccess.READ)
	if not file or file.get_length()<44 or file.get_length()>LIMIT:return {"status":"damaged"}
	if file.get_buffer(4).get_string_from_ascii()!=MAGIC:return {"status":"damaged"}
	var digest := file.get_buffer(32)
	var bytes := file.get_buffer(file.get_length()-36)
	if checksum(bytes)!=digest:return {"status":"damaged"}
	var envelope = bytes_to_var(bytes)
	if not envelope is Dictionary or not envelope.get("version") is int:return {"status":"damaged"}
	if envelope.version>VERSION:return {"status":"newer"}
	var data = migrate(envelope)
	if not Codec.validate(data):return {"status":"damaged"}
	return {"status":"ready","data":data}

func migrate(envelope: Dictionary) -> Variant:
	match envelope.version:
		1:return envelope.get("data")
	return null

func read(slot: int) -> Dictionary:
	if slot<0 or slot>=COUNT:return {"status":"damaged"}
	var primary := read_file(path(slot))
	if primary.status in ["ready","newer"]:return primary
	var backup := read_file(path(slot,".backup"))
	if backup.status=="ready":
		backup.status = "recovered"
		return backup
	if backup.status=="newer":return backup
	return primary if backup.status=="empty" else backup

func write(slot: int,data: Dictionary) -> Error:
	if slot<0 or slot>=COUNT or not Codec.validate(data):return ERR_INVALID_DATA
	var absolute := ProjectSettings.globalize_path(directory)
	var result := DirAccess.make_dir_recursive_absolute(absolute)
	if result!=OK:return result
	var dir := DirAccess.open(directory)
	if not dir:return ERR_CANT_OPEN
	var primary := path(slot).get_file()
	var temp := path(slot,".tmp").get_file()
	var backup := path(slot,".backup").get_file()
	var status: String = read_file(path(slot)).status
	if status=="newer" or (status!="ready" and read(slot).status=="newer"):return ERR_UNAVAILABLE
	var payload := var_to_bytes({"version":VERSION,"data":data})
	if payload.size()>LIMIT-36:return ERR_INVALID_DATA
	var file := FileAccess.open(directory+"/"+temp,FileAccess.WRITE)
	if not file:return FileAccess.get_open_error()
	file.store_buffer(MAGIC.to_ascii_buffer())
	file.store_buffer(checksum(payload))
	file.store_buffer(payload)
	file.flush()
	file.close()
	if read_file(directory+"/"+temp).status!="ready":return ERR_FILE_CORRUPT
	if status=="ready":
		# Every point in rotation retains either the primary or the previous good generation.
		if dir.file_exists(backup):
			result = dir.remove(backup)
			if result!=OK:return result
		result = dir.rename(primary,backup)
		if result!=OK:return result
	elif dir.file_exists(primary):
		result = dir.remove(primary)
		if result!=OK:return result
	return dir.rename(temp,primary)
