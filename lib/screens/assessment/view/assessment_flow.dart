import 'dart:convert';
import 'dart:developer';

import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:cio_instructions/service/assessment_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constants/colors.dart';

import '../controller/assessment_controller.dart';

import 'package:google_fonts/google_fonts.dart';


class AssessmentScreen extends StatefulWidget {
  final bool? isReassess;
  const AssessmentScreen({super.key, this.isReassess = false});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final PageController pageController;
  final AssessmentController c = Get.find<AssessmentController>();
  final DashboardController dashboardController = Get.find<DashboardController>();
  late Future<bool> _futureInitialize;

  @override
  void initState() {
    super.initState();
    _futureInitialize=_initializeAssessment();
  }


  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  // --- Navigation Logic ---
  void nextPage() async {
    FocusScope.of(context).unfocus();
    if (c.currentPageIndex.value < c.questions.length) {
      if (c.currentPageIndex.value == c.questions.length - 1) {
        c.currentPageIndex.value++;
        pageController.jumpToPage(c.currentPageIndex.value);
      } else {
        c.currentPageIndex.value++;
        pageController.animateToPage(
          c.currentPageIndex.value,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      submitAssessment();
      // Trigger update for Header ID specifically
      c.update(['header']);
    }
  }


  void prevPage() async {
    if (c.currentPageIndex.value > 0) {
      c.currentPageIndex.value--;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['header']);
    } else {
      bool? shouldPop = await _showConfirmDialog2() ?? false;
      if (shouldPop) {
        _exitAssessment();
      }
    }
  }

  void submitAssessment()async{
    final List<QuestionsModel> answeredQuestions = c.questions.where((q) => q.answer.trim().isNotEmpty).toList();
    if(answeredQuestions.isEmpty){
      log("questions is empty");
      return;
    };
    var result =await AssessmentAPI.submitAssessData(
        name: dashboardController.nameController.text.trim(),
        mobile: dashboardController.mobileController.text.trim(),
        otp: dashboardController.otpController.text.trim(),
        companyName: dashboardController.companyController.text,
        questions: answeredQuestions);
    log("result $result");


  }

  void _exitAssessment() {
    c.initializeQuestions();
    dashboardController.cleanDashboardController();
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false);
  }

  Future<bool> _onWillPop() async {
    bool? shouldPop = await _showConfirmDialog2() ?? false;
    if (shouldPop) {
      _exitAssessment();
    }
    return false;
  }

  Future<bool?> _showConfirmDialog2() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirm", style: TextStyle(color: kDeepPurple, fontWeight: FontWeight.bold)),
        content: const Text("Do you want to start over?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kNeonPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<bool> _initializeAssessment()async{
    log("initializeAssessment");
    c.currentPageIndex.value = 0;
    pageController = PageController(initialPage: c.currentPageIndex.value);
    try{
      if(c.rawQuestions.isEmpty){
        List<QuestionsModel> questions =await AssessmentAPI.getQuestions();
        if(questions.isNotEmpty){
          c.setRawQuestions=questions;
          return true;
        }
      }
      c.initializeQuestions();
      log("already have raw questions");
      return true;
    }catch(e){
      log("something went wrong initializing assessment");
    }
    return false;
  }


  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final contentHeight = screenHeight * 0.75;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) Navigator.pop(context);
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: kLightPurpleBg,

          body: FutureBuilder(
            future: _futureInitialize,
            builder: (context, snapshot) {
              if(snapshot.connectionState==ConnectionState.waiting){
               return Center(child: CircularProgressIndicator());
              }
              if(snapshot.hasError){
                return Center(child: Text("Something went wrong"));
              }
              if(!snapshot.hasData){
                return Center(child: Text("Something went wrong"));
              }
              if(snapshot.data==false){
                return Center(child: Text("Something went wrong"));
              }

              return Stack(
                children: [

                  SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [

                        // 1. HEADER (Outside PageView)
                        // It will scroll up/down with the page, but won't animate left/right
                        GetBuilder<AssessmentController>(
                            id: 'header',
                            builder: (controller) {
                              bool isThankYou = controller.currentPageIndex.value >= controller.questions.length;
                              return _buildStaticHeader(isThankYou: isThankYou);
                            }
                        ),

                        // 2. PAGE VIEW (The Question Cards)
                        // Wrapped in Transform to overlap the header
                        Transform.translate(
                          offset: const Offset(0, -40),
                          child: SizedBox(
                            height: contentHeight, // Give it height to render
                            child: PageView.builder(
                              controller: pageController,
                              physics: const NeverScrollableScrollPhysics(), // Disable swipe
                              itemCount: c.questions.length + 1, // +1 for Thank You screen
                              itemBuilder: (context, index) {
                                log("currentPage $index");

                                // Thank You Card
                                if (index == c.questions.length) {
                                  return SingleChildScrollView(child: _buildThankYouCard());
                                }

                                // Question Card
                                QuestionsModel? question = c.questions.isNotEmpty ? c.questions[index] : null;
                                if (question == null) return Container();

                                return SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      _buildQuestionCard(index, question),
                                      const SizedBox(height: 50), // Bottom padding
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
          ),
        ),
      ),
    );
  }

  // --- Static Header (Updates via GetBuilder, doesn't slide) ---
  Widget _buildStaticHeader({required bool isThankYou}) {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,

          colors: [kNeonPurple, kDeepPurple],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Stack(
        children: [
          // Texture Circles
          Positioned(top: -60, right: -60, child: _circleTexture(220, 0.1)),
          Positioned(bottom: 60, left: -40, child: _circleTexture(160, 0.05)),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Assessment",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: _onWillPop,
                      )
                    ],
                  ),
                  Text("Your response is valuable to us",style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600,fontSize: 12),),
                  const Spacer(),

                  // Progress Bar (Hidden on Thank You Screen)
                  if (!isThankYou)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "Question ${c.currentPageIndex.value + 1}/${c.questions.length}",
                            style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (c.currentPageIndex.value + 1) / c.questions.length,
                            minHeight: 8,

                            backgroundColor: Colors.black.withOpacity(0.2),

                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),

                      ],
                    )else
                      Text('Thanks for completing the assessment!', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white)),
                  const SizedBox(height: 60), // Space reserved for overlapping card
                ],
              ),

            ),
          ),
        ],
      ),
    );
  }

  Widget _circleTexture(double size, double opacity) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: Colors.white.withOpacity(opacity), shape: BoxShape.circle),
    );
  }

  // --- Question Card ---
  Widget _buildQuestionCard(int index, QuestionsModel question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: kNeonPurple.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Q${index + 1}. ${question.question}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2457),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            // Input Fields
            GetBuilder<AssessmentController>(
              id: 'page_wrapper',
              builder: (_) => Column(
                children: [
                  if (question.type == 'text_input')
                    _buildStyledTextField(question, index),

                  if (question.type == 'single_choice')
                    ...question.choices.map((choice) => _buildSelectionOption(choice, question, index)),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                if (index > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: prevPage,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.grey[400]!),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text("Previous", style: TextStyle(color: Colors.grey[600])),
                    ),
                  ),
                if (index > 0) const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kNeonPurple,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 4,
                      shadowColor: kNeonPurple.withOpacity(0.4),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Next", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Input Widgets ---

  Widget _buildStyledTextField(QuestionsModel question, int index) {
    return TextFormField(
      initialValue: question.answer,
      onChanged: (v) => c.setInput(v, index),
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: "Type your answer here...",
        filled: true,
        fillColor: Colors.grey[50],
        border:  OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kNeonPurple, width: 1)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kNeonPurple, width: 1.5)),
        contentPadding: const EdgeInsets.all(16),
      ),
      maxLines: 7,
    );
  }

  Widget _buildSelectionOption(String choice, QuestionsModel question, int index) {
    bool isSelected = choice == question.answer;
    return GestureDetector(
      onTap: () => c.setInput(choice, index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? kNeonPurple.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? kNeonPurple : Colors.grey[200]!,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              height: 20, width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? kNeonPurple : Colors.grey[400]!, width: 2),
                color: isSelected ? kNeonPurple : Colors.transparent,
              ),
              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                choice,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? kNeonPurple : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Thank You Card ---
  Widget _buildThankYouCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: kNeonPurple.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kNeonPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.thumb_up_alt_rounded, size: 60, color: kNeonPurple),
            ),
            const SizedBox(height: 30),
            Text(
              'Thank You!',
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: kDeepPurple,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Lorem Ipsum is simply dummy text of the printing and typesetting industry",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _exitAssessment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text("Start Over", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
class AssessmentScreen extends StatefulWidget {
  final bool? isReassess;

  const AssessmentScreen({super.key, this.isReassess = false});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final PageController pageController;

  final AssessmentController c = Get.find<AssessmentController>();
  final DashboardController dashboardController = Get.find<DashboardController>();

  Future<void> _initializeController() async {
    c.currentPageIndex.value = 0;

    pageController = PageController(initialPage: c.currentPageIndex.value);
  }

  /// --- Navigation Logic ---
  void nextPage() async {
    FocusScope.of(context).unfocus();

    if (c.currentPageIndex.value < c.questions.length) {
      if (c.currentPageIndex.value == c.questions.length - 1) {
        c.currentPageIndex.value++;
        pageController.jumpToPage(
          c.currentPageIndex.value,
        );
      }else{
        c.currentPageIndex.value++;
        pageController.animateToPage(
          c.currentPageIndex.value,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }

      c.update(['header', 'progress_card']);
    }
    log("CurrentPage Index== ${c.currentPageIndex.value}");
  }

  void prevPage() async{
    if (c.currentPageIndex.value > 0) {
      c.currentPageIndex.value--;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['header', 'progress_card']);
    } else {
      bool? shouldPop = await _showConfirmDialog2() ?? false;
      if (shouldPop) {
        c.initializeQuestions();
        dashboardController.cleanDashboardController();
        if(mounted)  Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false,);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  Future<bool> _onWillPop() async {
    bool? shouldPop = await _showConfirmDialog2() ?? false;
    if (shouldPop) {
      c.currentPageIndex.value = 0;
      c.initializeQuestions();
      dashboardController.cleanDashboardController();
      if(mounted)  Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false,);
    }

    return false;
  }

  Future<bool?> _showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirm"),
        content: const Text("Are you sure you want to start over??"),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: Text("No", style: TextStyle(fontSize: 14)),
                ),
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


  Future<bool?> _showConfirmDialog2() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirm"),
        content: const Text("Do you want to Start Over?"),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    "No",
                    style: TextStyle(fontSize: 16, color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KCustomButton(
                  verticalPadding: 8,
                  buttonText: 'Yes',
                  onTap: () {
                   Navigator.pop(context,true);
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
         Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: GlobalAppBar(
          title: "CIO Instructions",
          isShowLeadingIcon: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20),
              /// Progress Card specific to this section
              GetBuilder<AssessmentController>(
                id: 'progress_card',
                builder: (_) {

                  final progress = c.getProgressForPage(
                    c.currentPageIndex.value,
                  );

                  if (c.currentPageIndex.value == c.questions.length) {
                    return SizedBox();
                  }

                  log("totalQues ${progress['total'] }");
                  log("currentQue ${progress['current']}");
                  return sectionProgressCard(
                    totalQuestion: progress['total'] ?? 0,
                    currentQuestion: progress['current'] ?? 0,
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
                          return thankYouScreen(
                            c: c,
                            pageController: pageController,
                            context: context,
                            dashboardController: dashboardController
                          );
                        }
                        QuestionsModel? question = c.questions.isNotEmpty
                            ? c.questions[index]
                            : null;
                        if (question == null) {
                          return Container();
                        }
                        return buildPageWrapper(
                          c,
                          index,
                          question.question,
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GetBuilder<AssessmentController>(
                                id: 'page_wrapper',
                                builder: (_) => Column(
                                  children: [
                                    if (question.type == 'text_input') ...[
                                      InputField(
                                        label: "Answer",
                                        hint: "Enter Answer",
                                        suffix: "",
                                        fillColor: Colors.grey.shade200,
                                        onChanged: (v) => c.setInput(v, index),
                                        initialValue: question.answer,
                                      ),
                                    ],
                                    if (question.type == 'single_choice') ...[
                                      for (String choice in question.choices)
                                        SelectionCard(
                                          label: choice,
                                          isSelected: choice == question.answer,
                                          onTap: () {
                                            c.setInput(choice, index);
                                          },
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(height: 30),

                              /// --- BOTTOM NAV ---
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: prevPage,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        backgroundColor: Colors.grey.shade200,
                                        side: BorderSide(
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.arrow_back_ios_new_outlined,
                                            color: Colors.grey.shade500,
                                          ),
                                          SizedBox(width: 10),
                                          const Text(
                                            "Previous",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 17,
                                            ),
                                          ),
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
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            "Next",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(
                                            Icons.arrow_forward_ios_outlined,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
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

                TextButton(
                  onPressed: () {
                    c.initializeQuestions();
                    c.currentPageIndex.value = 0;
                    pageController.jumpToPage(c.currentPageIndex.value);
                    c.update(['header', 'progress_card', 'page_wrapper']);
                  },
                  child: Text("Reasses"),
                ),
                TextButton(
                  onPressed: () {
                    log("myAsses ${c.questions}");
                  },
                  child: Text("show my assess"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
*/
