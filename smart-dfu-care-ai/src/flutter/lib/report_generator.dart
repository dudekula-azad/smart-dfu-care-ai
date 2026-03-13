import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportGenerator {

  static Future<void> generateReport({
    required String name,
    required String age,
    required String symptoms,
    required String imagePrediction,
    required String finalPrediction,
    required String confidence,
    required String imagePath,
    required Map aiPlan,
  }) async {

////////////////////////////////////////////////////////////
/// CREATE PDF
////////////////////////////////////////////////////////////

    final pdf = pw.Document();

////////////////////////////////////////////////////////////
/// LOAD IMAGE
////////////////////////////////////////////////////////////

    final image = pw.MemoryImage(
      File(imagePath).readAsBytesSync(),
    );

////////////////////////////////////////////////////////////
/// ADD PAGE
////////////////////////////////////////////////////////////

    pdf.addPage(

      pw.MultiPage(

        pageFormat: PdfPageFormat.a4,

        margin: const pw.EdgeInsets.all(30),

        build: (context) => [

////////////////////////////////////////////////////////////
/// HEADER
////////////////////////////////////////////////////////////

pw.Center(
  child: pw.Text(
    "SMART DFU CARE AI",
    style: pw.TextStyle(
      fontSize: 28,
      fontWeight: pw.FontWeight.bold,
    ),
  ),
),

pw.SizedBox(height: 10),

pw.Center(
  child: pw.Text(
    "AI Diabetic Foot Medical Report",
    style: const pw.TextStyle(
      fontSize: 14,
    ),
  ),
),

pw.Divider(),

////////////////////////////////////////////////////////////
/// PATIENT DETAILS
////////////////////////////////////////////////////////////

pw.Text(
  "Patient Details",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 5),

pw.Text("Name : $name"),
pw.Text("Age : $age"),

pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// FOOT IMAGE
////////////////////////////////////////////////////////////

pw.Text(
  "Uploaded Foot Image",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 10),

pw.Center(
  child: pw.Image(
    image,
    height: 200,
  ),
),

pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// IMAGE MODEL RESULT
////////////////////////////////////////////////////////////

pw.Text(
  "AI Image Diagnosis",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.Text("Prediction : $imagePrediction"),
pw.Text("Confidence : $confidence"),

pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// FINAL COMBINED DIAGNOSIS
////////////////////////////////////////////////////////////

pw.Text(
  "Final Diagnosis (Image + Symptoms)",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.Text(finalPrediction),

pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// PATIENT SYMPTOMS
////////////////////////////////////////////////////////////

pw.Text(
  "Patient Reported Symptoms",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.Text(symptoms),

pw.SizedBox(height: 25),

////////////////////////////////////////////////////////////
/// AI MEDICAL PLAN
////////////////////////////////////////////////////////////

pw.Text(
  "AI Medical Recommendations",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 10),

pw.Text(
  "Treatment Plan",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["treatment_plan"] ?? "No treatment plan available."),

pw.SizedBox(height: 10),

pw.Text(
  "Medication Guidance",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["medication_guidance"] ?? "Consult doctor for medication guidance."),

pw.SizedBox(height: 10),

pw.Text(
  "Diet Plan",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["diet_plan"] ?? "Follow diabetic friendly diet."),

pw.SizedBox(height: 10),

pw.Text(
  "Lifestyle Plan",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["lifestyle_plan"] ?? "Maintain healthy lifestyle."),

pw.SizedBox(height: 10),

pw.Text(
  "Exercise Plan",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["exercise_plan"] ?? "Light exercise recommended."),

pw.SizedBox(height: 10),

pw.Text(
  "Doctor Consultation",
  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
),

pw.Text(aiPlan["doctor_consultation"] ?? "Consult diabetologist or podiatrist."),

pw.SizedBox(height: 25),

////////////////////////////////////////////////////////////
/// PRESCRIPTION AREA
////////////////////////////////////////////////////////////

pw.Text(
  "Doctor Prescription",
  style: pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
  ),
),

pw.SizedBox(height: 10),

pw.Container(
  height: 100,
  decoration: pw.BoxDecoration(
    border: pw.Border.all(),
  ),
),

pw.SizedBox(height: 30),

////////////////////////////////////////////////////////////
/// FOOTER
////////////////////////////////////////////////////////////

pw.Center(
  child: pw.Text(
    "Generated by Smart DFU Care AI",
    style: const pw.TextStyle(fontSize: 12),
  ),
),

        ],
      ),
    );

////////////////////////////////////////////////////////////
/// SAVE FILE
////////////////////////////////////////////////////////////

    final directory = await getApplicationDocumentsDirectory();

    final file = File("${directory.path}/DFU_Report.pdf");

    await file.writeAsBytes(await pdf.save());

////////////////////////////////////////////////////////////
/// SHARE FILE
////////////////////////////////////////////////////////////

    await Share.shareXFiles(
      [XFile(file.path)],
      text: "Smart DFU Care AI Medical Report",
    );

  }

}