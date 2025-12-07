import 'package:flutter/material.dart';
import 'note_editor_screen.dart';
import 'package:my_app/database/database_helper.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> notes = [];

  bool selectionMode = false;                    // NEW
  Set<int> selectedIndexes = {};                 // NEW

  @override
  void initState() {
    super.initState();
    loadNotes();   // ← run when the screen opens
  }

  void loadNotes() async {
    final data = await DatabaseHelper.instance.getNotes();
    setState(() {
      notes = data;
    });
  }

  void _addNote() async {
    final newNote = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NoteEditorScreen(),
      ),
    );

    if (newNote != null) {
      await DatabaseHelper.instance.addNote(
        newNote['title'],
        newNote['text'],
      );
      loadNotes();
    }
  }

  // void _addNote() async {
  //   final newNote = await Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => const NoteEditorScreen(),
  //     ),
  //   );
  //
  //   if (newNote != null && newNote['title'] != null) {
  //     setState(() {
  //       notes.add({
  //         'title': newNote['title']!,
  //         'text': newNote['text']!,
  //       });
  //     });
  //   }
  // }

  void _editNote(int index) async {
    final editedNote = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(
          noteTitle: notes[index]['title'],
          noteText: notes[index]['text'],
          noteIndex: notes[index]['id'],
        ),
      ),
    );

    if (editedNote != null) {
      await DatabaseHelper.instance.updateNote(
        notes[index]['id'],
        editedNote['title'],
        editedNote['text'],
      );
      loadNotes();
    }
  }


  // void _editNote(int index) async {
  //   final editedNote = await Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => NoteEditorScreen(
  //         noteTitle: notes[index]['title'],
  //         noteText: notes[index]['text'],
  //         noteIndex: index,
  //       ),
  //     ),
  //   );
  //
  //   if (editedNote != null && editedNote['title'] != null) {
  //     setState(() {
  //       notes[index] = {
  //         'title': editedNote['title']!,
  //         'text': editedNote['text']!,
  //       };
  //     });
  //   }
  // }

  void _deleteSelectedNotes() async {
    for (int index in selectedIndexes) {
      await DatabaseHelper.instance.deleteNote(notes[index]['id']);
    }

    selectedIndexes.clear();
    selectionMode = false;

    loadNotes();
  }


  // void _deleteSelectedNotes() {
  //   setState(() {
  //     notes = [
  //       for (int i = 0; i < notes.length; i++)
  //         if (!selectedIndexes.contains(i)) notes[i]
  //     ];
  //     selectedIndexes.clear();
  //     selectionMode = false;
  //   });
  // }

  void _toggleSelection(int index) {
    setState(() {
      if (!selectionMode) selectionMode = true;

      if (selectedIndexes.contains(index)) {
        selectedIndexes.remove(index);
        if (selectedIndexes.isEmpty) selectionMode = false;
      } else {
        selectedIndexes.add(index);
      }
    });
  }

  void _selectAll() {
    setState(() {
      selectedIndexes =
      {for (int i = 0; i < notes.length; i++) i};
    });
  }

  void _reverseSelection() {
    setState(() {
      selectedIndexes = {
        for (int i = 0; i < notes.length; i++)
          if (!selectedIndexes.contains(i)) i
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // 🔽 TOP SELECTION BAR (appears when selectionMode=true)
      appBar: selectionMode
          ? AppBar(
        backgroundColor: Colors.lightGreenAccent,
        title: Text(
          "${selectedIndexes.length} selected",
          style:
          const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () {
            setState(() {
              selectionMode = false;
              selectedIndexes.clear();
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: _selectAll,
            child: const Text("Select All", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: _reverseSelection,
            child:
            const Text("Reverse", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: _deleteSelectedNotes,
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      )

      // 🔽 NORMAL MODE APPBAR
          : AppBar(
        title: const Text(
          "Welcome To Note's",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightGreenAccent,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.builder(
          itemCount: notes.length,
          itemBuilder: (context, index) {
            bool isSelected = selectedIndexes.contains(index);

            return Dismissible(
              key: Key("note_$index"),

              background: Container(
                color: Colors.blueAccent,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20),
                child: const Icon(Icons.edit, color: Colors.white),
              ),

              confirmDismiss: (direction) async {
                if (!selectionMode &&
                    direction == DismissDirection.startToEnd) {
                  _editNote(index);
                  return false;
                }
                return false;
              },

              child: Card(
                color: isSelected
                    ? Colors.lightGreenAccent.withOpacity(0.3)
                    : Colors.white.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: selectionMode
                      ? Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(index),
                  )
                      : null,

                  title: Text(
                    notes[index]['title'] ?? 'Untitled Note',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),

                  // Tap to select if in selection mode; otherwise open normally
                  onTap: () {
                    if (selectionMode) {
                      _toggleSelection(index);
                    } else {
                      selectionMode = true;
                      _toggleSelection(index);
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        backgroundColor: Colors.lightGreenAccent,
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}


