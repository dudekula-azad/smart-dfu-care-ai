import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'package:translator/translator.dart';

import 'report_generator.dart';

void main() {
  runApp(const SmartDFUApp());
}

class SmartDFUApp extends StatelessWidget {
  const SmartDFUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Smart DFU Care AI",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(),
    );
  }
}

////////////////////////////////////////////////////////////
/// LOGIN
////////////////////////////////////////////////////////////

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final nameController = TextEditingController();
  final ageController = TextEditingController();

  void startScan() {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanScreen(
          name: nameController.text,
          age: ageController.text,
        ),
      ),
    );

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Center(

        child: Padding(

          padding: const EdgeInsets.all(30),

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              const Text(
                "SMART DFU CARE AI",
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: nameController,
                decoration:
                const InputDecoration(labelText: "Patient Name"),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: "Age"),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: startScan,
                child: const Text("Start Scan"),
              )

            ],
          ),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// SCAN SCREEN
////////////////////////////////////////////////////////////

class ScanScreen extends StatefulWidget {

  final String name;
  final String age;

  const ScanScreen({
    super.key,
    required this.name,
    required this.age,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool pain=false;
  bool swelling=false;
  bool redness=false;
  bool pus=false;
  bool fever=false;
  final ImagePicker picker = ImagePicker();
  XFile? image;


  final TextEditingController symptomsController = TextEditingController();

  final translator = GoogleTranslator();

  late stt.SpeechToText speech;

  bool listening = false;

  String language = "English";

  final Map<String,String> languages = {
    "English":"en_US",
    "Hindi":"hi_IN",
    "Telugu":"te_IN",
    "Tamil":"ta_IN",
    "Kannada":"kn_IN"
  };

  @override
  void initState() {
    super.initState();
    speech = stt.SpeechToText();
  }

////////////////////////////////////////////////////////////
/// TRANSLATE
////////////////////////////////////////////////////////////

Future<String> translateToEnglish(String text) async {

  var translation = await translator.translate(text, to: 'en');

  return translation.text;

}

////////////////////////////////////////////////////////////
/// IMAGE
////////////////////////////////////////////////////////////

Future pickImage() async {

  final img = await picker.pickImage(source: ImageSource.gallery);

  if(img!=null){

    setState(() {
      image = img;
    });

  }

}

Future captureImage() async {

  final img = await picker.pickImage(source: ImageSource.camera);

  if(img!=null){

    setState(() {
      image = img;
    });

  }

}

////////////////////////////////////////////////////////////
/// SPEECH
////////////////////////////////////////////////////////////

void startListening() async {

  bool available = await speech.initialize();

  if(!available) return;

  setState(() {
    listening = true;
  });

  speech.listen(

    localeId: languages[language],

    onResult: (result){

      setState(() {
        symptomsController.text =
            result.recognizedWords;
      });

    },

  );

}

void stopListening(){

  speech.stop();

  setState(() {
    listening = false;
  });

}

////////////////////////////////////////////////////////////
/// ANALYZE
////////////////////////////////////////////////////////////

Future<void> analyze() async {
  List<String> selectedSymptoms = [];
  if(pain) selectedSymptoms.add("Pain");
  if(swelling) selectedSymptoms.add("Swelling");
  if(redness) selectedSymptoms.add("Redness");
  if(pus) selectedSymptoms.add("Pus discharge");
  if(fever) selectedSymptoms.add("Fever");

  String questionnaireSymptoms = selectedSymptoms.join(", ");
  if (image == null) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Upload image first")),
    );

    return;
  }

  try {

    String englishSymptoms = "";
    if (symptomsController.text.isNotEmpty) {
      englishSymptoms = await translateToEnglish(symptomsController.text);
    }

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("http://10.0.2.2:8000/predict"),
    );

    request.fields["pain"] = pain.toString();
    request.fields["swelling"] = swelling.toString();
    request.fields["redness"] = redness.toString();
    request.fields["pus"] = pus.toString();
    request.fields["fever"] = fever.toString();

    if (englishSymptoms.isNotEmpty){
      request.fields["symptoms"] = englishSymptoms;
    } else {
      request.fields["symptoms"] = "No Additional Symptoms";
    }

    request.files.add(
      await http.MultipartFile.fromPath(
      "file",
      image!.path,
    ),
    );

    var response = await request.send();

    var body = await response.stream.bytesToString();

    var data = json.decode(body);

    String imagePrediction =
        data["image_prediction"]?.toString() ?? "Unknown";

    String imageConfidence =
        data["image_confidence"]?.toString() ?? "0";

    String finalPrediction =
        data["final_prediction"]?.toString() ?? "Unknown";

    Map aiPlan = {};

    if (data["ai_plan"] != null) {
      aiPlan = Map<String, dynamic>.from(data["ai_plan"]);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          name: widget.name,
          age: widget.age,
          imagePath: image!.path,
          symptoms: symptomsController.text.isNotEmpty ? symptomsController.text : "No additional symptoms",
          questionnaireSymptoms: questionnaireSymptoms,
          imagePrediction: imagePrediction,
          imageConfidence: imageConfidence,
          finalPrediction: finalPrediction,
          aiPlan: aiPlan,
        ),
      ),
    );

  } catch (e) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Server error: $e")),
    );

  }

}

////////////////////////////////////////////////////////////
/// UI
////////////////////////////////////////////////////////////

@override
Widget build(BuildContext context) {

  return Scaffold(

    appBar: AppBar(title: const Text("DFU Scan")),

    body: Padding(

      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(

      child: Column(

        children: [

          Row(

            children: [

              image==null
                  ? Container(
                width:150,
                height:150,
                color: Colors.grey[300],
                child: const Icon(Icons.image,size:40),
              )
                  : Image.file(
                File(image!.path),
                width:150,
                height:150,
                fit: BoxFit.cover,
              ),

              const SizedBox(width:20),

              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(widget.name,
                      style: const TextStyle(
                          fontSize:20,
                          fontWeight: FontWeight.bold)),

                  Text("Age : ${widget.age}")

                ],
              )

            ],
          ),

          const SizedBox(height:20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

                ElevatedButton.icon(
                  onPressed: captureImage,
                  icon: const Icon(Icons.camera),
                  label: const Text("Camera")
                ),

                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text("Upload")
                ),

              ],
          ),

          const SizedBox(height:20),

////////////////////////////////////////////////////////////
/// ADD THIS DROPDOWN
////////////////////////////////////////////////////////////

          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(
              labelText: "Speech Language",
              border: OutlineInputBorder(),
            ),
            items: languages.keys.map((lang) {
              return DropdownMenuItem(
                value: lang,
                child: Text(lang),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                language = value!;
              });
            },
          ),

          const SizedBox(height:20),
          const Text(
            "Symptom Questionnaire",
            style: TextStyle(fontSize:18,fontWeight:FontWeight.bold),
          ),

          CheckboxListTile(
            title: const Text("Foot Pain"),
            value: pain,
            onChanged: (v){ setState(()=>pain=v!); },
          ),

          CheckboxListTile(
            title: const Text("Swelling"),
            value: swelling,
            onChanged: (v){ setState(()=>swelling=v!); },
          ),

          CheckboxListTile(
            title: const Text("Redness"),
            value: redness,
            onChanged: (v){ setState(()=>redness=v!); },
          ),

          CheckboxListTile(
            title: const Text("Pus discharge"),
            value: pus,
            onChanged: (v){ setState(()=>pus=v!); },
          ),

          CheckboxListTile(
            title: const Text("Fever"),
            value: fever,
            onChanged: (v){ setState(()=>fever=v!); },
          ),

////////////////////////////////////////////////////////////
/// SYMPTOMS TEXT FIELD
////////////////////////////////////////////////////////////

          TextField(
            controller: symptomsController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: "Additional Symptoms (optional)",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height:20),

          ElevatedButton.icon(

            icon: Icon(
                listening
                    ? Icons.mic_off
                    : Icons.mic
            ),

            label: Text(
                listening
                    ? "Stop Listening"
                    : "Speak Symptoms"
            ),

            onPressed: listening
                ? stopListening
                : startListening,

          ),

          const SizedBox(height:20),

          SizedBox(

            width: double.infinity,

            child: ElevatedButton(

                onPressed: analyze,

                child: const Text("Analyze")),

          )
    
        ],
      ),
    ),
    )
  );
}

}

////////////////////////////////////////////////////////////
/// RESULT SCREEN
////////////////////////////////////////////////////////////

class ResultScreen extends StatelessWidget {

  final String name;
  final String age;
  final String imagePath;
  final String symptoms;
  final String questionnaireSymptoms;
  final String imagePrediction;
  final String imageConfidence;
  final String finalPrediction;
  final Map aiPlan;

  const ResultScreen({
    super.key,
    required this.name,
    required this.age,
    required this.imagePath,
    required this.symptoms,
    required this.questionnaireSymptoms,
    required this.imagePrediction,
    required this.imageConfidence,
    required this.finalPrediction,
    required this.aiPlan,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Diagnosis Result"),
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            Image.file(
              File(imagePath),
              height:200,
            ),

            const SizedBox(height:20),

            Text("Patient : $name"),
            Text("Age : $age"),

            const SizedBox(height:20),

            Text("Image Prediction : $imagePrediction"),
            Text("Image Confidence : $imageConfidence"),

            const SizedBox(height:20),

            Text("Final Diagnosis : $finalPrediction"),

            const SizedBox(height:20),
            Text("Additional Symptoms : $symptoms"),
            
            const SizedBox(height:20),

            Text("Selected Symptoms (Questionnaire) :", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(questionnaireSymptoms.isEmpty ? "No symptoms selected" : questionnaireSymptoms),



            const SizedBox(height:20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                ElevatedButton.icon(
                  onPressed: (){

                    ReportGenerator.generateReport(
                      name: name,
                      age: age,
                      symptoms: questionnaireSymptoms + "\n\nAdditional Symptoms:\n" + symptoms,
                      imagePrediction: imagePrediction,
                      finalPrediction: finalPrediction,
                      confidence: imageConfidence,
                      imagePath: imagePath,
                      aiPlan: aiPlan,
                    );

                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("PDF"),
                ),

                const SizedBox(width:20),

                ElevatedButton.icon(
                  onPressed: (){

                    ReportGenerator.generateReport(
                      name: name,
                      age: age,
                      symptoms: questionnaireSymptoms + "\n\nAdditional Symptoms:\n" + symptoms,
                      imagePrediction: imagePrediction,
                      finalPrediction: finalPrediction,
                      confidence: imageConfidence,
                      imagePath: imagePath,
                      aiPlan: aiPlan,
                    );

                  },
                  icon: const Icon(Icons.share),
                  label: const Text("Share"),
                ),

              ],
            ),

          ],
        ),
      ),
    );
  }
}