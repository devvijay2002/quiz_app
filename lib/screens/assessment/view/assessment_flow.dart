

import 'dart:developer';

import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';


import '../../../components/custom_linear_indicator.dart';
import '../../../components/custom_selection.dart';
import '../../../components/global_app_bar.dart';
import '../../../components/input_field.dart';

import '../../../components/kcustom_button.dart';
import '../../../constants/colors.dart';

import '../widgets/page_wrapper.dart';

import '../controller/assessment_controller.dart';


class AssessmentScreen extends StatefulWidget {
  final bool? isReassess;
  const AssessmentScreen({super.key, this.isReassess=false});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final PageController pageController;

  final AssessmentController c = Get.find<AssessmentController>();




  Future<void> _initializeController() async {

    c.currentPageIndex.value=0;

    pageController = PageController(initialPage: c.currentPageIndex.value);

  }



  /// --- Navigation Logic ---
  void nextPage()async {

    FocusScope.of(context).unfocus();

    if (c.currentPageIndex.value < c.questions.length) {
      c.currentPageIndex.value++;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['header', 'progress_card']);

    }
    log("CurrentPage Index== ${c.currentPageIndex.value}");
  }


  void prevPage() {
    if (c.currentPageIndex.value > 0) {
      c.currentPageIndex.value--;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      c.update(['header', 'progress_card']);
    } else {
      Get.back();
    }
  }


  @override
  void initState() {
    super.initState();
    _initializeController();
  }
  Future<bool> _onWillPop() async {
    if (c.currentPageIndex.value != 0) {
      c.currentPageIndex.value=0;
      c.initializeQuestions();
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['page_wrapper', 'progress_card']);
      return false;
    } else {

      return await _showExitDialog() ?? false;
    }
  }

  Future<bool?> _showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Exit App"),
        content: const Text("Are you sure you want to close the app?"),
        actions: [
          Row(
            children: [
              Expanded(
                child:TextButton(onPressed: () {
                  Navigator.pop(context,false);
                }, child: Text("No",style: TextStyle(fontSize: 14),))
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KCustomButton(
                  verticalPadding: 8,
                  buttonText: 'Exit',
                  onTap: () {
                    SystemNavigator.pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {


    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: GlobalAppBar(title: "CIO Instructions",isShowLeadingIcon: false,),
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 40,),
              /// Progress Card specific to this section
              GetBuilder<AssessmentController>(
                id: 'progress_card',
                builder: (_) {
                  final progress = c.getProgressForPage(c.currentPageIndex.value);
                  if(c.currentPageIndex.value==c.questions.length){
                    return SizedBox();
                  }
                  return SectionProgressCard(
                    totalQuestion: progress['total']??0,
                    currentQuestion:  progress['current']??0,
                  );
                },
              ),

                /// --- SCROLLABLE CONTENT ---
              Expanded(
                child: GetBuilder<AssessmentController>(
                    id: 'page_wrapper',
                    builder: (_) {
                      return PageView.builder(
                        controller: pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          log("currentIndex $index");

                          if (index == c.questions.length) {
                            return _pageSummary(c);
                          }
                          QuestionsModel? question = c.questions.isNotEmpty ? c.questions[index] : null;
                          if (question == null) {
                            return Container();
                          }
                          return buildPageWrapper(c, index, question.question,
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GetBuilder<AssessmentController>(
                                      id: 'page_wrapper',
                                      builder: (_) =>
                                          Column(
                                              children: [
                                                if(question.type == 'text_input')...[
                                                  InputField(
                                                      label: "Answer",
                                                      hint: "Enter Answer",
                                                      suffix: "",
                                                      fillColor: Colors.grey.shade200,
                                                      onChanged: (v) => c.setInput(v, index),
                                                      initialValue: question.answer)
                                                ],
                                                if(question.type ==
                                                    'single_choice')...[
                                                  for(String choice in question.choices)
                                                    SelectionCard(
                                                      label: choice,
                                                      isSelected: choice == question.answer,
                                                      onTap: () {
                                                        c.setInput(choice, index);
                                                      },
                                                    )
                                                ],
                                              ]
                                          )
                                  ),
                                  SizedBox(height: 30,),
                                  /// --- BOTTOM NAV ---
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: prevPage,
                                          style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              backgroundColor: Colors.grey.shade200,
                                              side: BorderSide(color: Colors.grey.shade500)
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.arrow_back_ios_new_outlined, color: Colors.grey.shade500),
                                              SizedBox(width: 10),
                                              const Text("Previous", style: TextStyle(color: Colors.black,fontSize: 17)),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: nextPage,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: kPrimaryColor,
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            elevation: 0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Text("Next", style: TextStyle(color: Colors.white,fontSize: 17)),
                                              SizedBox(width: 10),
                                              Icon(Icons.arrow_forward_ios_outlined, color: Colors.white),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                          );
                        },
                      );
                    }
                ),
              ),


            ],
          ),
        ),

      ),
    );
  }

/// assessment summary
  Widget _pageSummary(AssessmentController c) {

    return GetBuilder<AssessmentController>(
      builder: (_) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                const SizedBox(height: 20),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "CIO Instruction Completed",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),

                TextButton(onPressed: () {
                  c.initializeQuestions();
                  c.currentPageIndex.value=0;
                  pageController.jumpToPage(
                    c.currentPageIndex.value,
                  );
                  c.update(['header', 'progress_card','page_wrapper']);
                }, child: Text("Reasses")) ,
                TextButton(onPressed: () {
                  log("myAsses ${c.questions}");
                }, child: Text("show my assess"))

              ],
            ),
          ),
        );
      }
    );
  }

}

