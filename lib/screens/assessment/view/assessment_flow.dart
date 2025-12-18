

import 'dart:developer';

import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../../components/custom_selection.dart';
import '../../../components/global_app_bar.dart';
import '../../../components/input_field.dart';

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
    log("CurrentPage Index== ${c.currentPageIndex.value}");
    FocusScope.of(context).unfocus();

    if (c.currentPageIndex.value < 17) {
      c.currentPageIndex.value++;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['header', 'progress_card']);

    }else{

    }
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

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: GlobalAppBar(title: "CIO Instructions",isShowLeadingIcon: false,),
      body: SafeArea(
        child: Column(
          children: [


              /// --- SCROLLABLE CONTENT ---
            Expanded(
              child: GetBuilder<AssessmentController>(
                  id: 'page_wrapper',
                  builder: (_) {
                    return PageView.builder(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        QuestionsModel? question = c.questions.isNotEmpty ? c
                            .questions[index] : null;
                        if (index == 17) {
                          return _pageSummary(c);
                        }
                        if (question == null) {
                          return Container();
                        }
                        return buildPageWrapper(c, index, question.question,
                            GetBuilder<AssessmentController>(
                                id: 'page_wrapper',
                                builder: (_) =>
                                    Column(
                                        children: [
                                          if(question.type == 'text_input')...[
                                            InputField(label: "",
                                                hint: "",
                                                suffix: "",
                                                onChanged: (v) =>
                                                    c.setInput(v, index),
                                                initialValue: question.answer)
                                          ],
                                          if(question.type ==
                                              'single_choice')...[
                                            for(String choice in question
                                                .choices)
                                              SelectionCard(
                                                label: 'choice',
                                                isSelected: choice ==
                                                    question.answer,
                                                onTap: () {
                                                  c.setInput(choice, index);
                                                },
                                              )
                                          ],
                                        ]
                                    )
                            )
                        );
                      },
                    );
                  }
              ),
            ),

            /// --- BOTTOM NAV ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.transparent,
                border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: prevPage,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.grey.shade300,
                        side: BorderSide(color: Colors.grey.shade500)
                      ),
                      child: const Text("Previous", style: TextStyle(color: Colors.black)),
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
                      child: const Text("Next", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            )
          ],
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

              ],
            ),
          ),
        );
      }
    );
  }

}

