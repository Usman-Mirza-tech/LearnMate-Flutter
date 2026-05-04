import 'package:flutter/material.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/models/paper_model.dart';
import 'package:insurancehero/question.dart';
import 'package:insurancehero/services/firebase/quizz_service.dart';
import 'package:insurancehero/services/recommendation/quiz_recommendation_service.dart';
import 'package:insurancehero/utils/colors.dart';
import 'package:insurancehero/utils/toast_message.dart';
import 'main.dart';
import 'models/question_model.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<PaperModel> allQuizz = [];
  List<PaperModel> recommendedQuizz = [];
  List<QuestionModel> questionsList = [];

  List<String> ids = ["Chemistry", "test"];

  List<dynamic> mySubjects = [];

  final QuizRecommendationService _recommendationService =
      QuizRecommendationService();

  bool _isLoadingRecommendations = false;

  Future<List<dynamic>> getMySubjects() async {
    List<dynamic> mySubjects = [];
    mySubjects = await QuizService().getMySubjects();
    return mySubjects;
  }

  int endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 30;
  int doneQUiz = 0;
  Future<void> init() async {
    mySubjects = await getMySubjects();
    await _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoadingRecommendations = true;
    });
    try {
      final recs =
          await _recommendationService.fetchRecommendedPapersForCurrentUser();
      if (!mounted) return;
      setState(() {
        recommendedQuizz = recs;
      });
    } catch (e) {
      // Ignore errors in recommendations and fall back to normal flow
      // They will simply not be shown.
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoadingRecommendations = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          centerTitle: true,
          title: const Text(
            'LearnMate',
            style: TextStyle(
              fontFamily: 'Calibri',
              fontSize: 18,
              color: Color(0xff000000),
            ),
            textAlign: TextAlign.center,
            softWrap: false,
          ),
          elevation: 1.5,
          bottom: const TabBar(
            labelColor: Color(0xff000000),
            indicatorColor: Color(0xff89e100),
            tabs: [
              Tab(text: 'My Subjects'),
              Tab(text: 'Recommended'),
            ],
          ),
        ),
        body: FutureBuilder<List<dynamic>>(
          future: getMySubjects(),
          builder: ((context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text("Please select subjects from profile"),
              );
            }

            mySubjects = snapshot.data!;

            return Container(
              padding:
                  EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
              height: double.infinity,
              width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xffffffff)),
              child: TabBarView(
                children: [
                  // Tab 1: My Subjects
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Expanded(
                        child: GridView.builder(
                          itemCount: mySubjects.length,
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            childAspectRatio:
                                MediaQuery.of(context).size.height > 300
                                    ? 0.9
                                    : 0.8,
                            crossAxisCount: 2,
                          ),
                          itemBuilder: (context, i) {
                            return subjectItem(
                              title: mySubjects[i],
                              onTap: () async {
                                allQuizz =
                                    await QuizService().getPaper(mySubjects[i]);
                                showsDialogue();
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Tab 2: Recommended
                  Column(
                    children: [
                      const SizedBox(height: 20),
                      
                      if (_isLoadingRecommendations)
                        const Expanded(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        Builder(
                          builder: (context) {
                            final String currentUid =
                                userController.userModel.value.uid ?? '';
                            final visibleRecommendations = recommendedQuizz
                                .where((paper) =>
                                    !(paper.attemptedUsers
                                            ?.contains(currentUid) ??
                                        false))
                                .toList();

                            if (visibleRecommendations.isEmpty) {
                              return const Expanded(
                                child: Center(
                                  child: Text(
                                    'No recommendations yet.\nComplete some quizzes to get started.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Calibri',
                                      fontSize: 16,
                                      color: Color(0xff7a7a7a),
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                itemCount: visibleRecommendations.length,
                                itemBuilder: (context, index) {
                                  final paper = visibleRecommendations[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Card(
                                      elevation: 4,
                                      shadowColor: lightGreenColor.withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => QuestionView(
                                                paper: paper,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              // Subject Icon
                                              Container(
                                                width: 50,
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: lightGreenColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: lightGreenColor,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.school,
                                                  color: Color(0xff89e100),
                                                  size: 24,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              // Content
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      paper.title ?? 'Quiz',
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'Calibri',
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w600,
                                                        color: Color(0xff000000),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${paper.subject ?? 'Subject'} • Lesson ${paper.lessonNo ?? ''}',
                                                      style: const TextStyle(
                                                        fontFamily: 'Calibri',
                                                        fontSize: 14,
                                                        color: Color(0xff7a7a7a),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.question_answer,
                                                          size: 16,
                                                          color: lightGreenColor,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          '${paper.questions?.length ?? 0} questions',
                                                          style: const TextStyle(
                                                            fontFamily: 'Calibri',
                                                            fontSize: 12,
                                                            color: Color(0xff7a7a7a),
                                                          ),
                                                        ),
                                                        const SizedBox(width: 16),
                                                        Icon(
                                                          Icons.access_time,
                                                          size: 16,
                                                          color: lightGreenColor,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          '${paper.time ?? 30} min',
                                                          style: const TextStyle(
                                                            fontFamily: 'Calibri',
                                                            fontSize: 12,
                                                            color: Color(0xff7a7a7a),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Action Button
                                              Container(
                                                width: 60,
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  color: lightGreenColor,
                                                  borderRadius: BorderRadius.circular(18),
                                                ),
                                                child: const Center(
                                                  child: Text(
                                                    'Start',
                                                    style: TextStyle(
                                                      fontFamily: 'Calibri',
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget crownIcon(
      {required Color borderColor,
      required String img,
      required String label,
      required VoidCallback onTap,
      double size = 45,
      double labelFontSize = 12,
      double labelGap = 5}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: size,
            width: size,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
                color: lightGrey,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(width: 3, color: borderColor)),
            child: Center(
                child: Image.asset(
              "assets/images/$img.png",
              height: 17,
              width: 21,
            )),
          ),
        ),
        SizedBox(height: labelGap),
        Text(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          label,
          style: TextStyle(
            fontFamily: 'Calibri',
            fontSize: labelFontSize,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Text title(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Calibri',
        fontSize: 18,
        color: Color(0xffcccccc),
        letterSpacing: 0.18,
        height: 2.388888888888889,
      ),
      textHeightBehavior:
          const TextHeightBehavior(applyHeightToFirstAscent: false),
      textAlign: TextAlign.center,
    );
  }

  Container imageBox(String img) {
    return Container(
      height: 110,
      width: 110,
      decoration: BoxDecoration(
        color: const Color(0xffffffff),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(width: 5.0, color: const Color(0xffe9e9e9)),
      ),
      child: Center(
        child: Container(
          height: 80,
          width: 80,
          decoration: BoxDecoration(
            color: const Color(0xfff6f6f6),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(width: 5.0, color: const Color(0xffe9e9e9)),
          ),
          child: Image.asset('assets/images/$img.png'),
        ),
      ),
    );
  }

  showsDialogue() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              padding: const EdgeInsets.all(20),
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xffF6F6F6),
                border: Border.all(
                  width: 5,
                  color: lightGrey,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Lessons",
                    style: TextStyle(
                        fontFamily: 'Calibri',
                        fontSize: 24,
                        color: Colors.black,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    height: 66,
                    child: ListView.builder(
                        itemCount: allQuizz.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        // physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (cnt, i) {
                          allQuizz[i]
                                  .attemptedUsers!
                                  .contains(userController.userModel.value.uid)
                              ? doneQUiz++
                              : null;
                          return crownIcon(
                            label: 'Lesson ${allQuizz[i].lessonNo ?? ""}',
                            borderColor: allQuizz[i].attemptedUsers!.contains(
                                    userController.userModel.value.uid)
                                ? lightGreenColor
                                : lightGrey,
                            onTap: () {
                              allQuizz[i].attemptedUsers!.contains(
                                      userController.userModel.value.uid)
                                  ? toastMessage("Quiz Already Completed")
                                  : Navigator.of(context)
                                      .push(MaterialPageRoute(
                                          builder: (context) => QuestionView(
                                                paper: allQuizz[i],
                                              )));
                            },
                            img: allQuizz[i].attemptedUsers!.contains(
                                    userController.userModel.value.uid)
                                ? "green-crown"
                                : "grey-crown",
                          );
                        }),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ),
          );
        });
  }

  Widget subjectItem({required String title, required VoidCallback onTap}) {
    double width = MediaQuery.of(context).size.width;
    return SizedBox(
      child: Column(
        children: [
          verticalGap(10),
          InkWell(
            onTap: onTap,
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: const Color(0xffffffff),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(width: 5.0, color: const Color(0xffe9e9e9)),
              ),
              child: Center(
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xfff6f6f6),
                    borderRadius: BorderRadius.circular(28),
                    border:
                        Border.all(width: 5.0, color: const Color(0xff89e100)),
                  ),
                  child: Image.asset('assets/images/english.png'),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style:  TextStyle(
                fontFamily: 'Calibri',
                fontSize: width*0.04,
                color: Color(0xff000000),
                letterSpacing: 0.18,
              ),
              textHeightBehavior:
                  const TextHeightBehavior(applyHeightToFirstAscent: false),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
