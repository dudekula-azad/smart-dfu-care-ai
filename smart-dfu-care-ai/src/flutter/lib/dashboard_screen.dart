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
    required String confidence,
    required String imagePath,

  }) async {

    final pdf = pw.Document();

    final image = pw.MemoryImage(
      File(imagePath).readAsBytesSync(),
    );

////////////////////////////////////////////////////////////
/// PAGE
////////////////////////////////////////////////////////////

    pdf.addPage(

      pw.Page(

        pageFormat: PdfPageFormat.a4,

        build: (context) {

          return pw.Column(

            crossAxisAlignment: pw.CrossAxisAlignment.start,

            children: [

////////////////////////////////////////////////////////////
/// HEADER
////////////////////////////////////////////////////////////

              pw.Center(
                child: pw.Text(
                  "SMART DFU CARE AI",
                  style: pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.Center(
                child: pw.Text(
                  "Diabetic Foot Medical Report",
                  style: const pw.TextStyle(fontSize: 14),
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Divider(),

////////////////////////////////////////////////////////////
/// PATIENT
////////////////////////////////////////////////////////////

              pw.Text(
                "Patient Details",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Text("Name : $name"),

              pw.Text("Age : $age"),

              pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// IMAGE
////////////////////////////////////////////////////////////

              pw.Center(
                child: pw.Image(
                  image,
                  height: 200,
                ),
              ),

              pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// RESULT
////////////////////////////////////////////////////////////

              pw.Text(
                "Diagnosis Result",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Text("Prediction : $imagePrediction"),

              pw.Text("Confidence : $confidence"),

              pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// SYMPTOMS
////////////////////////////////////////////////////////////

              pw.Text(
                "Patient Symptoms",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Text(symptoms),

              pw.SizedBox(height: 20),

////////////////////////////////////////////////////////////
/// TREATMENT
////////////////////////////////////////////////////////////

              pw.Text(
                "Treatment Plan",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Bullet(text: "Clean wound using antiseptic solution"),

              pw.Bullet(text: "Apply sterile dressing"),

              pw.Bullet(text: "Avoid pressure on the affected foot"),

              pw.Bullet(text: "Check foot daily for infection"),

////////////////////////////////////////////////////////////
/// DIET
////////////////////////////////////////////////////////////

              pw.SizedBox(height: 20),

              pw.Text(
                "Diet Plan",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Bullet(text: "Maintain controlled blood sugar"),

              pw.Bullet(text: "Increase fiber intake"),

              pw.Bullet(text: "Avoid high sugar foods"),

              pw.Bullet(text: "Drink sufficient water"),

////////////////////////////////////////////////////////////
/// LIFESTYLE
////////////////////////////////////////////////////////////

              pw.SizedBox(height: 20),

              pw.Text(
                "Lifestyle Plan",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Bullet(text: "Inspect feet daily"),

              pw.Bullet(text: "Wear protective footwear"),

              pw.Bullet(text: "Avoid walking barefoot"),

////////////////////////////////////////////////////////////
/// EXERCISE
////////////////////////////////////////////////////////////

              pw.SizedBox(height: 20),

              pw.Text(
                "Exercise Plan",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Bullet(text: "Light walking"),

              pw.Bullet(text: "Foot stretching exercises"),

              pw.Bullet(text: "Low impact cardio"),

////////////////////////////////////////////////////////////
/// DOCTOR
////////////////////////////////////////////////////////////

              pw.SizedBox(height: 20),

              pw.Text(
                "Doctor Consultation",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Text(
                "Consult a diabetologist or podiatrist immediately if symptoms worsen.",
              ),

////////////////////////////////////////////////////////////
/// PRESCRIPTION
////////////////////////////////////////////////////////////

              pw.SizedBox(height: 20),

              pw.Text(
                "Doctor Prescription",
                style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold),
              ),

              pw.Container(
                height: 80,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                ),
              ),

            ],
          );
        },
      ),
    );

////////////////////////////////////////////////////////////
/// SAVE
////////////////////////////////////////////////////////////

    final dir = await getApplicationDocumentsDirectory();

    final file = File("${dir.path}/dfu_report.pdf");

    await file.writeAsBytes(await pdf.save());

////////////////////////////////////////////////////////////
/// SHARE
////////////////////////////////////////////////////////////

    await Share.shareXFiles(
      [XFile(file.path)],
      text: "DFU Medical Report",
    );
  }
}