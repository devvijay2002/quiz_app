import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:cio_instructions/components/cache_image_network.dart';
import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:cio_instructions/service/assessment_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constants/colors.dart';

import '../controller/assessment_controller.dart';

import 'package:google_fonts/google_fonts.dart';

// --- THEME CONSTANTS ---
const Color kNeonPurple = Color(0xff913a81);
const Color kDeepPurple = Color(0xFF483D8B);
const Color kLightPurpleBg = Color(0xFFF3F3FB);
const Color kPrimaryColor = kNeonPurple;

class AssessmentScreen extends StatefulWidget {
  final bool?   isReassess;
  const AssessmentScreen({super.key, this.isReassess = false});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final AssessmentController c = Get.find<AssessmentController>();
  final DashboardController dashboardController = Get.find<DashboardController>();
  late Future<bool> _futureInitialize;

  // Add ScrollController
  final ScrollController _scrollController = ScrollController();

  // Timer variables
  Timer? _timer;
  int _remainingSeconds = 0;
  static const int _secondsPerQuestion = 10;

  @override
  void initState() {
    super.initState();
    _futureInitialize = _initializeAssessment();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // Initialize timer
  void _startTimer() {
    _remainingSeconds = c.questions.length * _secondsPerQuestion;
    _timer?. cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        // Auto-submit when timer reaches 0
        if (c.currentPageIndex.value < c.questions.length) {
          _autoCompleteAssessment();
        }
      }
    });
  }

  // Auto-complete assessment when timer ends
  void _autoCompleteAssessment() {
    c.currentPageIndex.value = c.questions.length;
    submitAssessment();
    c.update(['header', 'page_wrapper', 'bottom_buttons']);
  }

  // Format seconds to MM:SS
  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes. toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // Get timer color based on remaining time
  Color _getTimerColor() {
    double percentage = _remainingSeconds / (c.questions.length * _secondsPerQuestion);
    if (percentage > 0.5) {
      return Colors.white;
    } else if (percentage > 0.25) {
      return Colors.yellow[300]!;
    } else {
      return Colors.red[300]!;
    }
  }

  // --- Navigation Logic ---
  void nextPage() async {
    FocusScope.of(context).unfocus();
    if (c.currentPageIndex.value < c.questions. length) {
      c.currentPageIndex.value++;
      submitAssessment();
      c.update(['header', 'page_wrapper', 'bottom_buttons']);

      // Scroll to top with animation
      _scrollToTop();

      // Dispose timer when thank you section is shown
      if (c. currentPageIndex.value >= c.questions.length) {
        _timer?.cancel();
      }
    }
  }

  void prevPage() async {
    if (c.currentPageIndex.value > 0) {
      c.currentPageIndex.value--;
      c.update(['header', 'page_wrapper', 'bottom_buttons']);

      // Scroll to top with animation
      _scrollToTop();
    } else {
      bool?  shouldPop = await _showConfirmDialog2() ?? false;
      if (shouldPop) {
        _exitAssessment();
      }
    }
  }

  // Add method to scroll to top
  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void submitAssessment() async {
    final List<QuestionsModel> answeredQuestions =
    c.questions.where((q) => q.answer.  trim().isNotEmpty).toList();
    if (answeredQuestions.isEmpty) {
      log("questions is empty");
      return;
    }
    var result = await AssessmentAPI.submitAssessData(
        name: dashboardController.nameController.text.  trim(),
        mobile: dashboardController.mobileController.text.trim(),
        otp: dashboardController.otpController.text.trim(),
        companyName: dashboardController.companyController.text,
        questions: answeredQuestions);
    log("result $result");
  }

  void _exitAssessment() {
    _timer?.cancel();
    c.initializeQuestions();
    dashboardController.cleanDashboardController();
    if (mounted)
      Navigator.pushNamedAndRemoveUntil(
          context, Routes.dashboardScreen, (route) => false);
  }

  Future<bool> _onWillPop() async {
    bool? shouldPop = await _showConfirmDialog2() ?? false;
    if (shouldPop) {
      _exitAssessment();
    }
    return false;
  }

  Future<bool? > _showConfirmDialog2() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirm",
            style: TextStyle(color: kDeepPurple, fontWeight:  FontWeight.bold)),
        content: const Text("Do you want to start over?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:   const Text("No", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kNeonPurple,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<bool> _initializeAssessment() async {
    log("initializeAssessment");
    c.currentPageIndex.value = 0;
    try {
      if (c.rawQuestions.isEmpty) {
        List<QuestionsModel> questions = await AssessmentAPI.getQuestions();
        if (questions.isNotEmpty) {
          c.setRawQuestions = questions;
          c.initializeQuestions();
          // Start timer after questions are loaded
          _startTimer();
          return true;
        }
      }
      c.initializeQuestions();
      log("already have raw questions");
      // Start timer
      _startTimer();
      return true;
    } catch (e) {
      log("something went wrong initializing assessment");
    }
    return false;
  }


  List<String> surprisesIcons=[

  ];

  @override
  Widget build(BuildContext context) {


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
          resizeToAvoidBottomInset: true,
          body: FutureBuilder(
              future: _futureInitialize,
              builder: (context, snapshot) {
                if (snapshot.  connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError ||
                    !  snapshot.hasData ||
                    snapshot.data == false) {
                  return const Center(child:   Text("Something went wrong"));
                }

                return Column(
                  children: [

                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          children: [

                            GetBuilder<AssessmentController>(
                                id: 'header',
                                builder: (controller) {
                                  bool isThankYou =
                                      controller.currentPageIndex.  value >=
                                          controller.questions.length;
                                  return _buildStaticHeader(
                                      isThankYou: isThankYou);
                                }),


                            Transform.translate(
                              offset: const Offset(0, -40),
                              child: GetBuilder<AssessmentController>(
                                id: 'page_wrapper',
                                builder: (_) {
                                  int currentIndex = c.currentPageIndex.value;

                                  // Show Thank You Card
                                  if (currentIndex >= c.questions.length) {
                                    return _buildThankYouCard();
                                  }

                                  // Show Question Card
                                  QuestionsModel?  question =
                                  c.questions.  isNotEmpty
                                      ?  c.questions[currentIndex]
                                      : null;
                                  if (question == null) return Container();

                                  return _buildQuestionCard(
                                      currentIndex, question);
                                },
                              ),
                            ),

                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    ),


                    SafeArea(
                      child:  GetBuilder<AssessmentController>(
                        id: 'bottom_buttons',
                        builder:   (_) {
                          int currentIndex = c.currentPageIndex.value;


                          if (currentIndex >= c.questions.  length) {
                            return const SizedBox. shrink();
                          }

                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color:   Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black. withOpacity(0.1),
                                  blurRadius:   10,
                                  offset:   const Offset(0, -5),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                if (currentIndex > 0)
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: prevPage,
                                      style:  OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 15),
                                        side:
                                        BorderSide(color: Colors. grey[400]!),
                                        shape:   RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.  circular(14)),
                                      ),
                                      child: Text("Previous",
                                          style:  TextStyle(
                                              color:   Colors.grey[600])),
                                    ),
                                  ),
                                if (currentIndex > 0) const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: nextPage,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kNeonPurple,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      shape:  RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius. circular(14)),
                                      elevation: 4,
                                      shadowColor: kNeonPurple.withOpacity(0.4),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:  MainAxisAlignment.center,
                                      children: [
                                        Text("Next",
                                            style:  TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight. bold)),
                                        SizedBox(width: 8),
                                        Icon(Icons.  arrow_forward_rounded,
                                            color: Colors.white, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }),
        ),
      ),
    );
  }

  /// --- Static Header ---
  Widget _buildStaticHeader({required bool isThankYou}) {
    return Container(
      width: double.infinity,
      height: 270,
      decoration: const BoxDecoration(
        gradient:   LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment. topCenter,
          colors: [kNeonPurple, kDeepPurple],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -60, right: -60, child: _circleTexture(220, 0.1)),
          Positioned(bottom:   60, left: -40, child: _circleTexture(160, 0.05)),
          SafeArea(
            child:   Padding(
              padding:
              const EdgeInsets.  symmetric(horizontal: 24.0, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:  MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Assessment",
                        style:  TextStyle(
                            fontSize:  24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: _onWillPop,
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text("Your response is valuable to us",
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                      // Timer widget - only show when not on thank you page
                      if (! isThankYou)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _getTimerColor().withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child:  Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: _getTimerColor(),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _formatTime(_remainingSeconds),
                                style: TextStyle(
                                  color:  _getTimerColor(),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10,),
                  if (!  isThankYou)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "Question ${c.currentPageIndex.value + 1}/${c.questions.length}",
                            style: const TextStyle(
                                color: Colors.  white70,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (c.currentPageIndex.value + 1) /
                                c.questions.length,
                            minHeight: 8,
                            backgroundColor: Colors.  black.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors. white),
                          ),
                        ),
                      ],
                    )
                  else
                    Text('Thanks for completing the assessment!',
                        style: GoogleFonts.poppins(
                            fontSize:   14, color: Colors.white)),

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
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: Colors.white. withOpacity(opacity), shape: BoxShape.circle),
    );
  }

  /// --- Question Card (Without Buttons) ---
  Widget _buildQuestionCard(int index, QuestionsModel question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius. circular(24),
          boxShadow:  [
            BoxShadow(
              color:   kNeonPurple.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (question.image != null && question.image!.isNotEmpty) ...[
              Center(
                child: Container(
                  constraints:
                  const BoxConstraints(maxHeight: 140, maxWidth: 270),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.  circular(16),
                    child: KCustomImageNetwork(
                      imageUrl: question.image ??  '',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              "Q${index + 1}. ${question.question}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2457),
                height: 1.4,
              ),
            ),
            const SizedBox(height:  24),

            // Input Fields
            Column(
              children: [
                if (question.type.  toLowerCase() == 'text_input')
                  _buildStyledTextField(question, index),
                if (question. type. toLowerCase() == 'single_choice')
                  ...  question.choices
                      .map((choice) => _buildSelectionOption(choice, question, index)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// --- Input Widgets ---
  Widget _buildStyledTextField(QuestionsModel question, int index) {
    return TextFormField(
      key: Key(index.toString()),
      initialValue: question.answer,
      onChanged: (v) => c.setInput(v, index),
      style: const TextStyle(fontSize: 16),
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        hintText: "Type your answer here...",
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:   const BorderSide(color: kNeonPurple, width: 1)),
        focusedBorder: OutlineInputBorder(
            borderRadius:   BorderRadius.circular(12),
            borderSide:  const BorderSide(color: kNeonPurple, width:  1.5)),
        contentPadding: const EdgeInsets.all(16),
      ),
      maxLines: 6,
    );
  }

  Widget _buildSelectionOption(
      String choice, QuestionsModel question, int index) {
    bool isSelected = choice == question.answer;
    return GestureDetector(
      onTap: () => c.setInput(choice, index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical:   14),
        decoration: BoxDecoration(
          color: isSelected ?   kNeonPurple.  withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? kNeonPurple : Colors.grey[200]!,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius:  BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isSelected ? kNeonPurple : Colors.grey[400]!,
                    width:  2),
                color: isSelected ? kNeonPurple : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                choice,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? kNeonPurple :  Colors.  black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// --- Thank You Card ---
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
              color:   kNeonPurple. withOpacity(0.15),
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
                color: kNeonPurple.  withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child:   const Icon(Icons.thumb_up_alt_rounded,
                  size: 60, color: kNeonPurple),
            ),
            const SizedBox(height: 30),
            Text(
              'Thank You! ',
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: kDeepPurple,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "We value your contribution.  Please accept this exclusive gift as a gesture of our gratitude.",
              textAlign: TextAlign.  center,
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
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child:   const Text("Start Over",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}