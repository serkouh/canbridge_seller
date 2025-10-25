import 'package:canbridge_seller/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller/src/presentation/widgets/text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/main.dart';
import 'package:flutter/material.dart';

import '../../core/color_constants.dart';

class LanguagesWidget extends StatefulWidget {
  LanguagesWidget({
    super.key,
    required this.onLanguageSelected,
    required this.value,
  });

  final Function(String) onLanguageSelected;
  final String value;

  @override
  State<LanguagesWidget> createState() => _LanguagesWidgetState();
}

class _LanguagesWidgetState extends State<LanguagesWidget> {
  final TextEditingController languageController = TextEditingController();
  List<String> selectedLanguages = [];

  @override
  void initState() {
    super.initState();
    // Initialize the text field with the incoming value
    languageController.text = widget.value;
    if (widget.value.isNotEmpty) {
      selectedLanguages = widget.value.split(', ').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLanguageBottomSheet(context),
      child: TextFieldWidget(
        hintText: "Select preferred languages",
        controller: languageController,
        isPassword: false,
        validationFunction: _basicValidation,
        textInputType: TextInputType.text,
        textFieldWidth: MediaQuery.of(context).size.width,
        onValueChange: (value) {},
        maxLines: 1,
        borderCircular: 10,
        icon: Icon(Icons.language, color: ColorConstants().primaryColor),
        showIcon: true,
        isEnabled: false,
        filledColor: ColorConstants().screenColor,
      ),
    );
  }

  String? _basicValidation(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  void _showLanguageBottomSheet(BuildContext context) {
    List<String> languages = ['English', 'French', 'Spanish', 'Arabic'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateBottomSheet) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Select Preferred Languages",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                ...languages.map((lang) {
                  final isSelected = selectedLanguages.contains(lang);
                  return GestureDetector(
                    onTap: () {
                      setStateBottomSheet(() {
                        setState(() {
                          if (isSelected) {
                            selectedLanguages.remove(lang);
                          } else {
                            selectedLanguages.add(lang);
                          }
                        });
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(lang, style: const TextStyle(fontSize: 16)),
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? ColorConstants()
                                      .primaryColor
                                      .withOpacity(0.2)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? ColorConstants().primaryColor
                                    : Colors.grey.shade400,
                              ),
                            ),
                            width: 24,
                            height: 24,
                            child: isSelected
                                ? Icon(Icons.check,
                                    size: 16,
                                    color: ColorConstants().primaryColor)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 20),
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () {
                    final selected = selectedLanguages.join(', ');
                    languageController.text = selected;
                    widget.onLanguageSelected(selected);
                    Navigator.pop(context);
                  },
                  text: 'Confirm',
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          );
        });
      },
    );
  }
}
