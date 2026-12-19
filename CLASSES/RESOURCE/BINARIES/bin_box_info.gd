class_name BinBoxInfo extends Serializable

const SIZE: int = 0xC
const ADDRESS_TYPE: int = 0x08
const REGION_GRID_SIZE: int = 8

enum Type {
	UNKNOWN = -1,
	HITBOX_ALT,
	HITBOX,
	HURTBOX,
	REGION_BACK,
	COLLISION_EXTEND,
	SPECIAL,
	REGION_FRONT,
}

var x_offset: int		# i16
var y_offset: int		# i16
var width: int			# u16
var height: int			# u16
var type: Type			# u16
var crop_x_offset: int	# i8
var crop_y_offset: int	# i8


func serialize() -> PackedByteArray:
	var stream: StreamPeerBuffer = StreamPeerBuffer.new()
	stream.big_endian = big_endian
	
	stream.put_16(x_offset)
	stream.put_16(y_offset)
	stream.put_u16(width)
	stream.put_u16(height)
	stream.put_u16(type)
	stream.put_8(crop_x_offset)
	stream.put_8(crop_y_offset)
	
	return stream.data_array


func deserialize(bin_data: PackedByteArray, is_big_endian: bool) -> void:
	var stream: StreamPeerBuffer = StreamPeerBuffer.new()
	stream.data_array = bin_data
	stream.big_endian = is_big_endian
	
	x_offset = stream.get_16()
	y_offset = stream.get_16()
	width = stream.get_u16()
	height = stream.get_u16()
	type = stream.get_u16() as Type
	crop_x_offset = stream.get_8()
	crop_y_offset = stream.get_8()


func is_region() -> bool:
	return (type == Type.REGION_BACK or type == Type.REGION_FRONT)


func get_region_offset() -> Vector2i:
	return Vector2i(crop_x_offset, crop_y_offset) * REGION_GRID_SIZE


func get_position() -> Vector2i:
	return Vector2i(x_offset, y_offset)


func get_size() -> Vector2i:
	return Vector2i(width, height)
	

func get_position_f() -> Vector2:
	return Vector2(x_offset, y_offset)


func get_size_f() -> Vector2:
	return Vector2(width, height)
