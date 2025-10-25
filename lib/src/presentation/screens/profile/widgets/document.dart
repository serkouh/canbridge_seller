import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart';

import '/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

import '../../../../../main.dart';
import '../../../widgets/heading.dart';

class DocumentWidget extends StatelessWidget {
  DocumentWidget({
    super.key,
    required this.title,
    required this.imgUrl,
    required this.expDate,
  });
  final String? expDate;
  final String title;
  File? selectedFile;
  String? imgUrl;
  String? fileName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.all(constants.responsivePadding20),
      margin: EdgeInsets.only(
          top: constants.responsivePadding10,
          bottom: constants.responsivePadding10,
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      decoration: BoxDecoration(
        color: ColorConstants().screenColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              offset: const Offset(0, 0),
              blurRadius: 9,
              spreadRadius: 1,
              color: ColorConstants().secondaryColor.withOpacity(0.1))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: constants.responsiveFontSize16,
                color: ColorConstants().secondaryColor),
          ),
          const SizedBox(
            height: 10,
          ),
          ExpirationDateWidget(expDate: expDate), // Expiration date widget
          const SizedBox(
            height: 10,
          ),
          GestureDetector(
            onTap: () {
              pickFile();
            },
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: ColorConstants().secondaryColor.withOpacity(0.2))),
              alignment: Alignment.center,
              child: ((selectedFile?.path.length ?? 0) > 1)
                  ? (selectedFile?.path.endsWith('.pdf') ?? false)
                      ? pdf.PDFView(
                          filePath: selectedFile?.path,
                          enableSwipe: true,
                          swipeHorizontal: true,
                          autoSpacing: false,
                          pageFling: true,
                        )
                      : Image.file(
                          selectedFile!,
                          fit: BoxFit.cover,
                        )
                  : imgUrl.toString().length > 5
                      ? imgUrl.toString().endsWith('.pdf')
                          ? pdf.PDFView(
                              filePath: imgUrl.toString(),
                              enableSwipe: true,
                              swipeHorizontal: true,
                              autoSpacing: false,
                              pageFling: true,
                            )
                          : Image.network(
                              imgUrl.toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                'assets/images/no-record-found.png',
                                fit: BoxFit.cover,
                              ),
                            )
                      : Text(
                          "Document not chosen",
                          style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: constants.responsiveFontSize14,
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null) {
      selectedFile = File(result.files.single.path!);
      fileName = basename(selectedFile?.path ?? "");
    }
  }
}

class ExpirationDateWidget extends StatefulWidget {
  const ExpirationDateWidget({
    super.key,
    required this.expDate,
  });

  final String? expDate;

  @override
  _ExpirationDateWidgetState createState() => _ExpirationDateWidgetState();
}

class _ExpirationDateWidgetState extends State<ExpirationDateWidget> {
  String? pickedDate;

  @override
  void initState() {
    super.initState();
    pickedDate = widget.expDate ?? null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.all(constants.responsivePadding20),
      margin: EdgeInsets.only(
          top: constants.responsivePadding10,
          bottom: constants.responsivePadding10,
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      decoration: BoxDecoration(
        color: ColorConstants().screenColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              offset: const Offset(0, 0),
              blurRadius: 9,
              spreadRadius: 1,
              color: ColorConstants().secondaryColor.withOpacity(0.1))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Expiration Date",
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: constants.responsiveFontSize16,
                    color: ColorConstants().secondaryColor),
              ),
              GestureDetector(
                onTap: () async {
                  DateTime? selectedDate = await showDatePicker(
                    context: context,
                    initialDate: pickedDate == null
                        ? DateTime.now()
                        : DateTime.parse(pickedDate!),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2101),
                  );
                  if (selectedDate != null) {
                    setState(() {
                      pickedDate = "${selectedDate.toLocal()}".split(' ')[0];
                    });
                  }
                },
                child: Text(
                  "Pick Expiration Date",
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: constants.responsiveFontSize12,
                      color: ColorConstants().primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          // Display picked date if available
          pickedDate != null
              ? Text(
                  "Picked Date: $pickedDate",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: constants.responsiveFontSize14,
                    color: ColorConstants().secondaryColor,
                  ),
                )
              : Text(
                  "No date selected",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: constants.responsiveFontSize14,
                    color: ColorConstants().secondaryColor,
                  ),
                ),
        ],
      ),
    );
  }
}
