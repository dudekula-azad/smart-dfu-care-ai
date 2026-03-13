from fastapi import FastAPI, UploadFile, File, Form
import tensorflow as tf
import numpy as np
import cv2
from tensorflow.keras.applications.efficientnet import preprocess_input

app = FastAPI()

MODEL_PATH = "final_patch_model.keras"
model = tf.keras.models.load_model(MODEL_PATH)

IMG_SIZE = 224

############################################
# IMAGE PREPROCESS
############################################

def preprocess(img):

    img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
    img = cv2.resize(img, (IMG_SIZE, IMG_SIZE))
    img = img.astype("float32")
    img = preprocess_input(img)
    img = np.expand_dims(img, axis=0)

    return img

############################################
# IMAGE MODEL
############################################

def predict_image(img):

    img = preprocess(img)

    pred = float(model.predict(img)[0][0])

    confidence = float(pred) if pred > 0.5 else float(1 - pred)

    if pred > 0.5:
        result = "Ulcer Detected"
    else:
        result = "Healthy Skin"

    return result, confidence

############################################
# COMBINE IMAGE + QUESTIONNAIRE
############################################

def combine_prediction(image_prediction, pain, swelling, redness, pus, fever):

    score = 0

    if pain: score += 1
    if swelling: score += 1
    if redness: score += 1
    if pus: score += 2
    if fever: score += 1

    if image_prediction == "Ulcer Detected":
        score += 3

    if score >= 4:
        return "High Ulcer Risk"

    if score >= 2:
        return "Medium Ulcer Risk"

    return "Low Ulcer Risk"

############################################
# AI MEDICAL PLAN
############################################

def generate_ai_plan(image_prediction, final_prediction):

    if image_prediction == "Ulcer Detected" or final_prediction == "High Ulcer Risk":

        return {
            "treatment_plan":
            "Clean the wound daily using sterile saline. Apply sterile dressing and avoid pressure.",

            "medication_guidance":
            "Doctor may prescribe antibiotics and antiseptic creams.",

            "diet_plan":
            "High protein diet, low sugar foods, diabetic friendly meals.",

            "lifestyle_plan":
            "Avoid walking barefoot. Inspect feet daily.",

            "exercise_plan":
            "Gentle circulation exercises without pressure on ulcer foot.",

            "doctor_consultation":
            "Consult diabetologist or podiatrist immediately."
        }

    elif image_prediction == "Healthy Skin" and final_prediction == "Medium Ulcer Risk":

            return {
        "treatment_plan":
        "Maintain good foot hygiene and monitor injuries.",

        "medication_guidance":
        "No medication needed unless symptoms appear.",

        "diet_plan":
        "Balanced diabetic friendly diet.",

        "lifestyle_plan":
        "Keep feet clean and moisturized.",

        "exercise_plan":
        "Light walking and stretching.",

        "doctor_consultation":
        "Routine diabetic checkups recommended."
        }

    

############################################
# API ENDPOINT
############################################

@app.post("/predict")
async def predict(
        file: UploadFile = File(...),
        symptoms: str = Form(""),
        pain: bool = Form(False),
        swelling: bool = Form(False),
        redness: bool = Form(False),
        pus: bool = Form(False),
        fever: bool = Form(False)
):

    contents = await file.read()

    nparr = np.frombuffer(contents, np.uint8)

    img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

    image_prediction, confidence = predict_image(img)

    final_prediction = combine_prediction(
        image_prediction,
        pain,
        swelling,
        redness,
        pus,
        fever
    )

    ai_plan = generate_ai_plan(image_prediction,final_prediction)

    return {

        "image_prediction": image_prediction,
        "image_confidence": round(confidence,3),
        "final_prediction": final_prediction,
        "ai_plan": ai_plan

    }