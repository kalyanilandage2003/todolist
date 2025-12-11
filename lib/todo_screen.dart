import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:todo_list/database.dart';
import 'todo_model.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State createState() => _TodoScreenState();
}

class _TodoScreenState extends State {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  List<ToDoModel> todoCardsList = [
    ToDoModel(
      title: "India",
      description: "India is a Country in South Asia",
      date: "Aug 17, 2025",
    ),
  ];

  List colorsList = [
    Color.fromRGBO(250, 232, 232, 1),
    Color.fromRGBO(232, 237, 250, 1),
    Color.fromRGBO(250, 249, 232, 1),
    Color.fromRGBO(250, 232, 250, 1),
  ];

  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    List<Map> cardList = await TodoDatabase().getTodoItems();
    log("CARD LIST: $cardList");
    for (var element in cardList) {
      todoCardsList.add(
        ToDoModel(
          date: element['date'],
          description: element['description'],
          title: element['title'],
          id: element['id'],
        ),
      );
    }
    setState(() {});
  }

  void clearController() {
    titleController.clear();
    descriptionController.clear();
    dateController.clear();
  }

  void submit(bool doEdit, [ToDoModel? obj]) {
    if (titleController.text.isNotEmpty &&
        descriptionController.text.isNotEmpty &&
        dateController.text.isNotEmpty) {
      if (doEdit) {
        //EDIT
        obj!.title = titleController.text;
        obj.description = descriptionController.text;
        obj.date = dateController.text;

        Map<String, dynamic> mapObj = {
          'title': obj.title,
          'description': obj.description,
          'date': obj.date,
          'id': obj.id,
        };
        TodoDatabase().updateTodoItem(mapObj);
      } else {
        //ADD
        todoCardsList.add(
          ToDoModel(
            title: titleController.text,
            description: descriptionController.text,
            date: dateController.text,
          ),
        );
        Map<String, dynamic> dataMap = {
          'title': titleController.text,
          'description': descriptionController.text,
          'date': dateController.text,
        };
        TodoDatabase().insertTodoItem(dataMap);
      }
      clearController();

      Navigator.of(context).pop();
      setState(() {});
    }
  }

  void showBottomSheet(bool doEdit, [ToDoModel? obj]) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Create To-Do Task",
                    style: GoogleFonts.quicksand(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                "Title",
                style: GoogleFonts.quicksand(
                  fontSize: 25,
                  color: Color.fromRGBO(2, 167, 177, 1),
                  fontWeight: FontWeight.w700,
                ),
              ),
              //TITLE
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                ),
              ),

              //DESCRIPTION
              SizedBox(height: 10),
              Text(
                "Description",
                style: GoogleFonts.quicksand(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(2, 167, 177, 1),
                ),
              ),

              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 40.0,
                    horizontal: 15.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Color(0xffFF6B35)),
                  ),
                ),
              ),

              //DATE
              Text(
                "Date",
                style: GoogleFonts.quicksand(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepOrange,
                ),
              ),

              TextField(
                controller: dateController,
                style: TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                  suffixIcon: Icon(Icons.calendar_month_outlined),
                ),

                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2026),
                  );
                  dateController.text = DateFormat.yMMMd().format(pickedDate!);
                },
              ),

              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      if (doEdit) {
                        submit(doEdit, obj);
                      } else {
                        //Add
                        submit(doEdit);
                      }
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        Color.fromRGBO(2, 167, 177, 1),
                      ),
                    ),
                    child: Text(
                      "Submit",
                      style: GoogleFonts.quicksand(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    log("_________IN BUILD__________");
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(2, 167, 177, 1),
        title: Text(
          "To-do List",
          style: TextStyle(
            fontSize: 30,
            color: Color.fromRGBO(255, 255, 255, 1),
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: todoCardsList.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Container(
              decoration: BoxDecoration(
                color: colorsList[index % colorsList.length],
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  Row(
                    children: [
                      //icon
                      Container(
                        margin: EdgeInsets.only(top: 10, left: 10),
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Image.asset(
                            "assets/todooo.png",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              todoCardsList[index].title,
                              style: GoogleFonts.quicksand(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              todoCardsList[index].description,
                              style: GoogleFonts.quicksand(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Text(
                          todoCardsList[index].date,
                          style: GoogleFonts.quicksand(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () {
                            titleController.text = todoCardsList[index].title;
                            descriptionController.text =
                                todoCardsList[index].description;
                            dateController.text = todoCardsList[index].date;

                            showBottomSheet(true, todoCardsList[index]);
                          },
                          child: Icon(
                            Icons.edit,
                            size: 30,
                            color: Color.fromRGBO(2, 167, 177, 1),
                          ),
                        ),
                        SizedBox(width: 10),
                        GestureDetector(
                          onTap: () {
                            int id = todoCardsList[index].id;
                            todoCardsList.removeAt(index);
                            TodoDatabase().deleteTodoItem(id);
                            setState(() {});
                          },
                          child: Icon(
                            Icons.delete,
                            size: 30,
                            color: Color.fromRGBO(2, 167, 177, 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          clearController();
          showBottomSheet(false);
        },
        backgroundColor: Color.fromRGBO(2, 167, 177, 1),
        child: Icon(Icons.add, size: 30),
      ),
    );
  }
}
