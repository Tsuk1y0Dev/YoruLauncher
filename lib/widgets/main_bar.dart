import 'package:flutter/material.dart';

class MainBar extends StatefulWidget {
  MainBar({super.key});

  @override
  State<MainBar> createState() => _MainBarState();
}

class _MainBarState extends State<MainBar> {
  bool isResultExists = false;
  static const test = ['1', '2', '3'];
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: isResultExists
          ? EdgeInsets.only(left: 15.0, bottom: 11.0)
          : EdgeInsets.only(left: 15.0),
      width: double.infinity,
      decoration: ShapeDecoration(
        color: const Color(0xFF111111),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(45),
          side: const BorderSide(color: const Color(0xFF999999), width: 2),
        ),
      ),
      child: Column(
        children: [
          isResultExists
              ? ListView.builder(
                  itemBuilder: ((context, index) {
                    return Text(test[index]);
                  }),
                )
              : SizedBox.shrink(),
          TextField(
            style: TextStyle(fontSize: 20),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'command?',
            ),
            onChanged: (((value) => isResultExists = value.isNotEmpty)),
          ),
        ],
      ),
    );
  }
}
