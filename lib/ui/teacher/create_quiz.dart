import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/services/firebase/pdf_parser_service.dart';
import 'package:insurancehero/services/firebase/firestore_seed.dart';
import 'package:insurancehero/utils/toast_message.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class CreateQuizView extends StatefulWidget {
  const CreateQuizView({super.key});

  @override
  State<CreateQuizView> createState() => _CreateQuizViewState();
}

class _CreateQuizViewState extends State<CreateQuizView> {
  bool isLoading = false;

  // Quiz file upload
  String pdfTitle = '';
  String pdfSubject = '';
  int pdfDuration = 30;
  File? selectedPdfFile;
  String? selectedFileName;

  final List<String> subjects = [
    'Mathematics',
    'English',
    'Science',
    'History',
    'Geography',
    'Physics',
    'Chemistry',
    'Biology',
    'Computer Science',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Create New Quiz',
          style: GoogleFonts.roboto(
            fontSize: 18,
            color: const Color(0xff000000),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
          child: Column(
            children: [
              verticalGap(20),
              verticalGap(20),
              _buildPDFJsonUpload(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPDFJsonUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Quiz from TXT/JSON',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xff000000),
          ),
        ),
        verticalGap(15),
        // Manual Input Fields
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xfff6f6f6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xffe9e9e9)),
          ),
          child: Column(
            children: [
              customTextField(
                hintText: 'Quiz Title *',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quiz title';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() => pdfTitle = value);
                },
              ),
              verticalGap(10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Select Subject *'),
                  underline: const SizedBox(),
                  value: pdfSubject.isEmpty ? null : pdfSubject,
                  items: subjects.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      pdfSubject = newValue ?? "";
                    });
                  },
                ),
              ),
              verticalGap(10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duration (minutes): $pdfDuration',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Slider(
                    value: pdfDuration.toDouble(),
                    min: 5,
                    max: 180,
                    divisions: 35,
                    label: '$pdfDuration min',
                    onChanged: (value) {
                      setState(() {
                        pdfDuration = value.toInt();
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        verticalGap(20),
        // File Selection
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xfff6f6f6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xffe9e9e9)),
          ),
          child: Column(
            children: [
              Icon(Icons.insert_drive_file,
                  size: 48, color: const Color(0xff89e100)),
              verticalGap(15),
              if (selectedFileName != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'File Selected',
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                            verticalGap(2),
                            Text(
                              selectedFileName!,
                              style: GoogleFonts.roboto(
                                fontSize: 11,
                                color: Colors.green[700],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                verticalGap(15),
              ],
              Text(
                selectedFileName == null
                    ? 'Select a TXT/JSON file'
                    : 'Change selected file',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff000000),
                ),
              ),
              verticalGap(8),
              Text(
                'Quiz file containing quiz questions',
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: const Color(0xffb4b4b4),
                ),
              ),
              verticalGap(15),
              isLoading
                  ? loadingWidget()
                  : Column(
                      children: [
                        fullWidthButton(
                          context: context,
                          title: 'Browse File',
                          buttonColor: const Color(0xff89e100),
                          shadowColor: const Color(0xff7ccc00),
                          onTap: () {
                            _pickQuizFile();
                          },
                        ),
                        verticalGap(10),
                        fullWidthButton(
                          context: context,
                          title: 'Upload & Convert',
                          buttonColor: const Color(0xff77c801),
                          shadowColor: const Color(0xff6bb500),
                          onTap: () {
                            _uploadAndConvertQuizFile();
                          },
                        ),
                      ],
                    ),
            ],
          ),
        ),
        verticalGap(15),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📋 Expected TXT Format:',
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              verticalGap(8),
              Text(
                'Q1. Question text?\nA) Option A\nB) Option B\nC) Option C\nD) Option D\nAnswer: B\n---',
                style: GoogleFonts.roboto(
                  fontSize: 10,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
        ),
        verticalGap(30),
      ],
    );
  }

  /// Pick quiz file using file_picker
  Future<void> _pickQuizFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
        dialogTitle: 'Select Quiz File (TXT/JSON)',
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;
        setState(() {
          selectedPdfFile = File(file.path!);
          selectedFileName = file.name;
        });
        print('✅ File selected: ${file.name}');
      } else {
        print('❌ No file selected');
      }
    } catch (e) {
      toastMessage('Error selecting file: $e');
      print('Error: $e');
    }
  }

  /// Upload and convert TXT/JSON quiz file
  Future<void> _uploadAndConvertQuizFile() async {
    if (pdfTitle.isEmpty) {
      toastMessage('Please enter quiz title');
      return;
    }

    if (pdfSubject.isEmpty) {
      toastMessage('Please select a subject');
      return;
    }

    if (selectedPdfFile == null) {
      toastMessage('Please select a quiz file');
      return;
    }

    setState(() => isLoading = true);

    try {
      final teacherBox = await Hive.openBox('teachers');
      var teacher = teacherBox.get('teacher') ?? {};
      String teacherId = teacher['uid'] ?? '';

      if (teacherId.isEmpty) {
        toastMessage('Teacher information not found');
        setState(() => isLoading = false);
        return;
      }

      print('📄 Parsing quiz file...');

      // Parse TXT or JSON quiz file to extract questions
      Map<String, dynamic> parsedQuizData =
          await PDFParserService.parseQuizFile(selectedPdfFile!);

      // Override with user-provided title, subject, and duration
      parsedQuizData['title'] = pdfTitle;
      parsedQuizData['subject'] = pdfSubject;
      parsedQuizData['duration'] = pdfDuration;

      print(
          '✅ Extracted ${parsedQuizData['questions']?.length ?? 0} questions');

      // Validate the parsed data
      if (!PDFParserService.validateQuizJSON(parsedQuizData)) {
        toastMessage('Invalid quiz data after parsing');
        setState(() => isLoading = false);
        return;
      }

      // Check if questions were extracted
      List<dynamic> questions = parsedQuizData['questions'] ?? [];
      if (questions.isEmpty) {
        toastMessage(
            'No questions extracted from the selected file. Please check the file format.');
        setState(() => isLoading = false);
        return;
      }

      // Add metadata
      parsedQuizData['fileMetadata'] = {
        'fileName': selectedFileName,
        'uploadedAt': DateTime.now(),
        'questionsCount': questions.length,
      };

      print(
          '📤 Uploading quiz with ${questions.length} questions to Firebase...');

      // Add to Firebase
      String courseId = await FirestoreSeed.addCourseFromJSON(
        subject: pdfSubject,
        teacherId: teacherId,
        courseData: parsedQuizData,
      );

      setState(() => isLoading = false);
      toastMessage(
          '✅ Quiz created successfully!\n📝 ${questions.length} questions extracted\n(ID: $courseId)');

      // Reset form
      setState(() {
        selectedPdfFile = null;
        selectedFileName = null;
        pdfTitle = '';
        pdfSubject = '';
        pdfDuration = 30;
      });

      Navigator.pop(context);
    } catch (e) {
      setState(() => isLoading = false);
      toastMessage('Error uploading quiz: $e');
      print('Upload Error: $e');
    }
  }
}
