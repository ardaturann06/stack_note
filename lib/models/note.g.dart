part of 'note.dart';

class NoteCategoryAdapter extends TypeAdapter<NoteCategory> {
  @override
  final int typeId = 0;

  @override
  NoteCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return NoteCategory.idea;
      case 1: return NoteCategory.code;
      case 2: return NoteCategory.note;
      case 3: return NoteCategory.link;
      default: return NoteCategory.note;
    }
  }

  @override
  void write(BinaryWriter writer, NoteCategory obj) {
    switch (obj) {
      case NoteCategory.idea: writer.writeByte(0); break;
      case NoteCategory.code: writer.writeByte(1); break;
      case NoteCategory.note: writer.writeByte(2); break;
      case NoteCategory.link: writer.writeByte(3); break;
    }
  }
}

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 1;

  @override
  Note read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Note(
      id: fields[0] as String,
      title: fields[1] as String,
      content: fields[2] as String,
      category: fields[3] as NoteCategory,
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.content)
      ..writeByte(3)..write(obj.category)
      ..writeByte(4)..write(obj.createdAt)
      ..writeByte(5)..write(obj.updatedAt);
  }
}