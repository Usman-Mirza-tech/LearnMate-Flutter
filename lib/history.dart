// ignore_for_file: unnecessary_brace_in_string_interps

import 'package:flutter/material.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/services/firebase/quizz_service.dart';
import 'models/quiz_history_model.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});
  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  int getNumeric(dynamic s) {
    var value = int.tryParse(s);
    return value ?? 0;
  }

  List<QuizHistoryModel> list = [];

  getMyQuizz() async {
    list = await QuizService().myQuizz();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getMyQuizz();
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
            'Quiz History & Stats',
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
            labelColor: Color(0xff89e100),
            unselectedLabelColor: Color(0xff7a7a7a),
            indicatorColor: Color(0xff89e100),
            tabs: [
              Tab(text: 'History'),
              Tab(text: 'Stats'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildHistoryTab(),
            _buildStatsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (list.isEmpty) {
      return const Center(
        child: Text('Your Quiz history will appear here.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.only(
          left: Gaps.horizontalPadding,
          right: Gaps.horizontalPadding,
          bottom: 20),
      itemCount: list.length,
      itemBuilder: (context, i) {
        return Padding(
          padding: const EdgeInsets.only(top: 25),
          child: historyListItem(
            title: list[i].type ?? '',
            level: list[i].level ?? '',
            img: list[i].img ?? '',
            time: list[i].time ?? '',
            day: list[i].day ?? '',
            totalQuestions: list[i].totalQuestions ?? '',
            right: getNumeric(list[i].correctAns),
            wrong: getNumeric(list[i].totalQuestions) -
                getNumeric(list[i].correctAns),
          ),
        );
      },
    );
  }

  Widget _buildStatsTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getStatsData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: Text('No stats available')); 
        }

        final stats = snapshot.data!;
        final userAccuracy = stats['userAccuracy'] as double;
        final globalAverage = stats['globalAverage'] as double;
        final totalQuizzes = stats['totalQuizzes'] as int;
        final accuracyData = stats['accuracyData'] as List<double>;

        return SingleChildScrollView(
          padding: EdgeInsets.all(Gaps.horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verticalGap(20),
              const Text(
                'Your Performance',
                style: TextStyle(
                  fontFamily: 'Calibri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff000000),
                ),
              ),
              verticalGap(15),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xfff6f6f6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffe9e9e9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Overall Accuracy',
                      style: TextStyle(
                        fontFamily: 'Calibri',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff7a7a7a),
                      ),
                    ),
                    verticalGap(10),
                    Text(
                      '${userAccuracy.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontFamily: 'Calibri',
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff89e100),
                      ),
                    ),
                    verticalGap(8),
                    Text(
                      'Total quizzes: $totalQuizzes',
                      style: const TextStyle(
                        fontFamily: 'Calibri',
                        fontSize: 13,
                        color: Color(0xff7a7a7a),
                      ),
                    ),
                  ],
                ),
              ),
              if (accuracyData.isNotEmpty) ...[
                verticalGap(25),
                const Text(
                  'Recent Performance Trend',
                  style: TextStyle(
                    fontFamily: 'Calibri',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xff000000),
                  ),
                ),
                verticalGap(12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xfff6f6f6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xffe9e9e9)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 160,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            accuracyData.length > 10
                                ? 10
                                : accuracyData.length,
                            (index) {
                              final displayIndex = accuracyData.length > 10
                                  ? accuracyData.length - 10 + index
                                  : index;
                              final accuracy = accuracyData[displayIndex];
                              final barHeight = (accuracy / 100) * 120;
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 22,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      color: accuracy >= 80
                                          ? const Color(0xff89e100)
                                          : accuracy >= 60
                                              ? Colors.orange
                                              : Colors.red,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  verticalGap(8),
                                  Text(
                                    '${accuracy.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontFamily: 'Calibri',
                                      fontSize: 10,
                                      color: Color(0xff7a7a7a),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      verticalGap(12),
                      const Text(
                        'Most recent quizzes on the right',
                        style: TextStyle(
                          fontFamily: 'Calibri',
                          fontSize: 12,
                          color: Color(0xff7a7a7a),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              verticalGap(25),
              const Text(
                'Comparison with Other Users',
                style: TextStyle(
                  fontFamily: 'Calibri',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff000000),
                ),
              ),
              verticalGap(12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xfff6f6f6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffe9e9e9)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Average',
                          style: TextStyle(
                            fontFamily: 'Calibri',
                            fontSize: 14,
                            color: Color(0xff000000),
                          ),
                        ),
                        Text(
                          '${userAccuracy.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontFamily: 'Calibri',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff89e100),
                          ),
                        ),
                      ],
                    ),
                    verticalGap(10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: userAccuracy / 100,
                        minHeight: 10,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xff89e100)),
                      ),
                    ),
                    verticalGap(18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Global Average',
                          style: TextStyle(
                            fontFamily: 'Calibri',
                            fontSize: 14,
                            color: Color(0xff000000),
                          ),
                        ),
                        Text(
                          '${globalAverage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontFamily: 'Calibri',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    verticalGap(10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: globalAverage / 100,
                        minHeight: 10,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.blue),
                      ),
                    ),
                    verticalGap(18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: userAccuracy >= globalAverage
                            ? const Color(0xffe8f7e9)
                            : const Color(0xfffff4e5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        userAccuracy >= globalAverage
                            ? '🎉 You\'re performing at or above the global average.'
                            : '💪 Keep practicing to exceed the global average.',
                        style: TextStyle(
                          fontFamily: 'Calibri',
                          fontSize: 13,
                          color: userAccuracy >= globalAverage
                              ? const Color(0xff2f7a36)
                              : const Color(0xffa55d00),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              verticalGap(25),
              const Text(
                'Performance Breakdown',
                style: TextStyle(
                  fontFamily: 'Calibri',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff000000),
                ),
              ),
              verticalGap(12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xfff6f6f6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffe9e9e9)),
                ),
                child: Column(
                  children: [
                    _buildBreakdownRow(
                        'Excellent (90-100%)',
                        _countQuizzesInRange(accuracyData, 90, 100),
                        const Color(0xff89e100)),
                    verticalGap(12),
                    _buildBreakdownRow('Good (70-89%)',
                        _countQuizzesInRange(accuracyData, 70, 89), Colors.green),
                    verticalGap(12),
                    _buildBreakdownRow('Average (50-69%)',
                        _countQuizzesInRange(accuracyData, 50, 69), Colors.orange),
                    verticalGap(12),
                    _buildBreakdownRow('Needs Improvement (0-49%)',
                        _countQuizzesInRange(accuracyData, 0, 49), Colors.red),
                  ],
                ),
              ),
              verticalGap(30),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreakdownRow(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Calibri',
              fontSize: 13,
              color: Color(0xff000000),
            ),
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(
            fontFamily: 'Calibri',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xff000000),
          ),
        ),
      ],
    );
  }

  int _countQuizzesInRange(List<double> accuracies, double min, double max) {
    return accuracies.where((acc) => acc >= min && acc <= max).length;
  }

  Future<Map<String, dynamic>> _getStatsData() async {
    final myQuizzes = await QuizService().myQuizz();
    final globalStats = await QuizService().getGlobalStats();

    if (myQuizzes.isEmpty) {
      return {
        'userAccuracy': 0.0,
        'globalAverage': globalStats['averageAccuracy'] ?? 0.0,
        'totalQuizzes': 0,
        'accuracyData': <double>[],
      };
    }

    double totalAccuracy = 0.0;
    final accuracyData = <double>[];

    for (var quiz in myQuizzes) {
      final total = getNumeric(quiz.totalQuestions);
      final correct = getNumeric(quiz.correctAns);
      if (total > 0) {
        final accuracy = (correct / total) * 100;
        accuracyData.add(accuracy);
        totalAccuracy += accuracy;
      }
    }

    final userAccuracy = accuracyData.isNotEmpty
        ? totalAccuracy / accuracyData.length
        : 0.0;

    return {
      'userAccuracy': userAccuracy,
      'globalAverage': globalStats['averageAccuracy'] ?? 0.0,
      'totalQuizzes': myQuizzes.length,
      'accuracyData': accuracyData,
    };
  }

  Row historyListItem({
    required String day,
    required String img,
    required String level,
    required String title,
    required String time,
    required String totalQuestions,
    required int right,
    required int wrong,
  }) {
    double width = MediaQuery.of(context).size.width;
    return Row(
      children: [
        Container(
          height: 105,
          width: 93,
          decoration: BoxDecoration(
            color: const Color(0xfff6f6f6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(width: 2, color: const Color(0xffe9e9e9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0xffe9e9e9),
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Image.network(
                img,
                scale: 3,
              ),
              Text(
                'Lesson $level',
                style: const TextStyle(
                  fontFamily: 'Calibri',
                  fontSize: 14,
                  color: Color(0xff000000),
                  letterSpacing: 0.14,
                ),
                softWrap: false,
              ),
            ],
          ),
        ),
        horizontalGap(15),
        Expanded(
          child: SizedBox(
            height: 105,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$title Quiz',
                    maxLines: 2,
                    style: const TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontFamily: 'Calibri',
                      fontSize: 20,
                      color: Color(0xff000000),
                      fontWeight: FontWeight.w700,
                    ),
                    softWrap: false,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xffffffff),
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(
                              width: 1.5, color: const Color(0xffe9e9e9)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xffe9e9e9),
                              offset: Offset(0, 2),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/grey-clock.png',
                          scale: 3,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${day}, ${time}',
                        style: TextStyle(
                          fontFamily: 'Calibri',
                          fontSize: width * 0.035,
                          color: const Color(0xff7a7a7a),
                          letterSpacing: 0.14,
                        ),
                        softWrap: false,
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Total Questions: ${totalQuestions}',
                    style: const TextStyle(
                      fontFamily: 'Calibri',
                      fontSize: 12,
                      color: Color(0xffb4b4b4),
                    ),
                    softWrap: false,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      flex: right,
                      child: Container(
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xff89e100),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(3),
                            bottomLeft: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: wrong,
                      child: Container(
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xffE9E9E9),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(3),
                            bottomRight: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
