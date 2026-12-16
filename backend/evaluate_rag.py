"""
AgriAI RAG Evaluation Suite (RAGAS + GPT-4o LLM-as-a-Judge)
Evaluates retrieval and generation quality across 55 diverse test cases
spanning all 5 indexed crop PDFs: Brinjal, Castor, Cumin, Guava, and Papaya
(including English, Gujarati, Hindi, and typo/farmer-style queries).
"""
import argparse
import json
import sys
import datetime
import hashlib
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from typing import List, Dict, Any

BACKEND_DIR = Path(__file__).resolve().parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from datasets import Dataset
from openai import OpenAI
from langchain_openai import ChatOpenAI, OpenAIEmbeddings

from app.core.config import settings
from app.services.embedding_service import MultilingualEmbeddingService
from app.services.vector_store_service import VectorStoreService
from app.services.language_service import LanguageService
from app.services.intent_service import IntentService
from app.services.chat_service import ChatOrchestrationService
from app.services.llm_service import OpenAILLMService


EVAL_CASES: List[Dict[str, str]] = [
    # ================= BRINJAL (11 cases) =================
    {
        "id": "BRINJAL_01",
        "crop": "Brinjal",
        "language": "en",
        "question": "i am planning to grow brinal give me tips",
        "ground_truth": "Choose wilt-resistant brinjal varieties or grafted seedlings on resistant Solanum rootstocks, rotate crops for 3+ years with non-solanaceous crops, maintain soil pH 6.0-6.8, avoid excess nitrogen, and manage foliar leaf spots and whitefly vectors early.",
    },
    {
        "id": "BRINJAL_02",
        "crop": "Brinjal",
        "language": "en",
        "question": "What are the symptoms of Early Leaf Spot in brinjal and how does soil pH relate to it?",
        "ground_truth": "Early leaf spot causes small circular to irregular chlorotic spots (2-8 mm) on older lower leaves turning greyish-brown with dark margins (Cercospora) or concentric rings with yellow halo (Alternaria). Soil pH does not directly diagnose leaf spot, though brinjal prefers pH 6.0-6.8.",
    },
    {
        "id": "BRINJAL_03",
        "crop": "Brinjal",
        "language": "en",
        "question": "What are the leaf symptoms of Brinjal Mosaic Virus and how does it spread?",
        "ground_truth": "Brinjal Mosaic Virus (caused by viruses like CMV, PVY, or TMV) produces alternating dark-green and light-green or yellow mosaic mottling, blistering, puckering, and narrowing of the leaf lamina. CMV and PVY are spread non-persistently by aphids, while TMV spreads via mechanical contact, hands, tools, and infected debris.",
    },
    {
        "id": "BRINJAL_04",
        "crop": "Brinjal",
        "language": "en",
        "question": "How is Brinjal Leaf Curl virus transmitted and prevented?",
        "ground_truth": "Leaf curl virus (Begomovirus) causes upward/downward curling, crinkling, and stunted bushy growth. It is transmitted by whiteflies (Bemisia tabaci); raise seedlings in insect-proof net houses, rogue infected plants early, and control whitefly vectors.",
    },
    {
        "id": "BRINJAL_05",
        "crop": "Brinjal",
        "language": "en",
        "question": "What causes Little Leaf of brinjal and how do you manage it?",
        "ground_truth": "Little leaf of brinjal is a phytoplasma disorder transmitted by leafhoppers (Hishimonus phycitis), producing tiny, narrow, soft, pale-green leaves and bushy witches-broom shoots. Uproot infected plants and control leafhopper vectors.",
    },
    {
        "id": "BRINJAL_06",
        "crop": "Brinjal",
        "language": "en",
        "question": "What is the recommended NPK and organic fertilizer practice for brinjal?",
        "ground_truth": "Apply well-decomposed FYM or compost before planting and balanced NPK based on soil testing; avoid excessive nitrogen because tender shoots attract whiteflies, jassids, and shoot-and-fruit borers.",
    },
    {
        "id": "BRINJAL_07",
        "crop": "Brinjal",
        "language": "en",
        "question": "How does soil moisture and drainage affect brinjal wilt and foliar diseases?",
        "ground_truth": "Poor drainage and waterlogging predispose brinjal roots to bacterial/fungal wilt and root stress, while drought stress combined with whitefly feeding accelerates plant decline.",
    },
    {
        "id": "BRINJAL_08",
        "crop": "Brinjal",
        "language": "en",
        "question": "How do you manage shoot and fruit borer or sucking pests in brinjal?",
        "ground_truth": "Use pheromone traps, clip and destroy infested shoots and bored fruits, avoid excess nitrogen, use yellow sticky traps for whiteflies/aphids, and apply recommended IPM/insecticides when threshold is reached.",
    },
    {
        "id": "BRINJAL_09",
        "crop": "Brinjal",
        "language": "gu",
        "question": "રીંગણમાં પાનના ટપકાં અને વાયરસના રોગો કેવી રીતે અટકાવવા?",
        "ground_truth": "રીંગણમાં પાનના ટપકાં માટે રોગમુક્ત બીજ, પાક ફેરબદલી અને ભલામણ મુજબ ફૂગનાશક છંટકાવ કરવો; વાયરસ માટે સફેદ માખી નિયંત્રણ, નેટ હાઉસમાં ધરૂ ઉછેર અને ચેપગ્રસ્ત છોડ દૂર કરવા.",
    },
    {
        "id": "BRINJAL_10",
        "crop": "Brinjal",
        "language": "hi",
        "question": "बैंगन की फसल के लिए सही मिट्टी का pH और खाद प्रबंधन क्या है?",
        "ground_truth": "बैंगन के लिए pH 6.0-6.8 और अच्छी जल निकासी वाली मिट्टी उपयुक्त है। गोबर की खाद तथा मिट्टी परीक्षण के अनुसार संतुलित NPK का उपयोग करें और अधिक नाइट्रोजन से बचें।",
    },
    {
        "id": "BRINJAL_11",
        "crop": "Brinjal",
        "language": "en",
        "question": "Does soil EC or organic matter directly diagnose viral infection in brinjal?",
        "ground_truth": "No, EC and organic matter are general soil-health indicators and cannot detect or diagnose viral infections such as Begomovirus in brinjal.",
    },

    # ================= CASTOR (11 cases) =================
    {
        "id": "CASTOR_01",
        "crop": "Castor",
        "language": "en",
        "question": "What causes Fusarium Wilt in castor and how should it be managed?",
        "ground_truth": "Fusarium Wilt in castor is caused by Fusarium oxysporum f. sp. ricini surviving in soil and seed. Management includes resistant hybrids/varieties, fungicide/Trichoderma seed treatment, crop rotation, and removing wilted plants.",
    },
    {
        "id": "CASTOR_02",
        "crop": "Castor",
        "language": "en",
        "question": "What fertilizer and soil management practices are recommended for castor?",
        "ground_truth": "Apply balanced NPK fertilizer based on soil testing, incorporate organic matter/FYM, avoid excessive nitrogen that causes succulent growth, and ensure well-drained soil.",
    },
    {
        "id": "CASTOR_03",
        "crop": "Castor",
        "language": "en",
        "question": "What are the symptoms and spread conditions for Bacterial Leaf Spot in castor?",
        "ground_truth": "Bacterial Leaf Spot (caused by Xanthomonas axonopodis pv. ricini) starts as small, dark-green, water-soaked, angular spots bounded by leaf veins near tips and margins, turning dark brown to black with yellow halos. It is seed-borne, survives in debris, and spreads rapidly in warm, rainy, windy weather.",
    },
    {
        "id": "CASTOR_04",
        "crop": "Castor",
        "language": "en",
        "question": "How is Alternaria leaf blight in castor identified and managed?",
        "ground_truth": "Alternaria blight causes irregular brown necrotic spots with concentric rings on leaves leading to defoliation. Manage with clean seed, crop rotation, removal of crop debris, and recommended fungicides.",
    },
    {
        "id": "CASTOR_05",
        "crop": "Castor",
        "language": "en",
        "question": "How should castor semilooper and capsule borer pests be controlled?",
        "ground_truth": "Monitor early larval stages, collect and destroy egg masses/larvae, conserve natural enemies, use pheromone/light traps, and apply recommended botanical or selective insecticides at threshold.",
    },
    {
        "id": "CASTOR_06",
        "crop": "Castor",
        "language": "en",
        "question": "What soil pH and drainage conditions are ideal for castor?",
        "ground_truth": "Castor performs best in deep, well-drained loam to sandy-loam soils without waterlogging; extreme pH or salinity impairs nutrient uptake and increases wilt susceptibility.",
    },
    {
        "id": "CASTOR_07",
        "crop": "Castor",
        "language": "en",
        "question": "How does excess nitrogen affect castor disease and pest risk?",
        "ground_truth": "Excess nitrogen produces lush, succulent vegetative growth that increases susceptibility to grey mold, foliar blight, and sucking/defoliating insect pests.",
    },
    {
        "id": "CASTOR_08",
        "crop": "Castor",
        "language": "en",
        "question": "What seed treatment is recommended before sowing castor?",
        "ground_truth": "Treat castor seeds with recommended fungicide or Trichoderma bio-agent before sowing to protect against seed-borne and soil-borne wilt pathogens.",
    },
    {
        "id": "CASTOR_09",
        "crop": "Castor",
        "language": "gu",
        "question": "એરંડામાં સુકારો અને અલ્ટરનેરિયા પાનના ડાઘનું નિયંત્રણ કેવી રીતે કરવું?",
        "ground_truth": "એરંડામાં સુકારા માટે પ્રતિરોધક જાતો, બીજ માવજત (ફૂગનાશક/ટ્રાયકોડર્મા) અને પાક ફેરબદલી અપનાવો; અલ્ટરનેરિયા પાનના ડાઘ માટે રોગમુક્ત બીજ, પાક અવશેષોનો નિકાલ અને ભલામણ કરેલ ફૂગનાશકનો છંટકાવ કરો.",
    },
    {
        "id": "CASTOR_10",
        "crop": "Castor",
        "language": "hi",
        "question": "अरंडी की फसल में खाद और मिट्टी प्रबंधन कैसे करें?",
        "ground_truth": "अरंडी में मिट्टी परीक्षण के अनुसार संतुलित NPK और जैविक खाद का उपयोग करें, अधिक नाइट्रोजन से बचें, और जल भराव से बचाव के लिए अच्छी जल निकासी रखें।",
    },
    {
        "id": "CASTOR_11",
        "crop": "Castor",
        "language": "en",
        "question": "What nutrient deficiency symptoms can appear on castor leaves?",
        "ground_truth": "Nitrogen deficiency causes pale/yellowing older leaves, while potassium or micronutrient imbalances cause marginal chlorosis/necrosis and weak capsule filling; confirm with soil testing.",
    },

    # ================= CUMIN (11 cases) =================
    {
        "id": "CUMIN_01",
        "crop": "Cumin",
        "language": "gu",
        "question": "જીરું માટે ખાતર અને રોગ નિયંત્રણ જણાવો",
        "ground_truth": "જીરુંમાં રોગ નિયંત્રણ માટે સંતુલિત ખાતર વ્યવસ્થાપન (માટી પરીક્ષણ મુજબ મર્યાદિત નાઈટ્રોજન અને સંતુલિત પોટેશિયમ), રોગમુક્ત બીજની વાવણી, બીજ માવજત અને વધુ ભેજ/પાણી ભરાવ ટાળવો.",
    },
    {
        "id": "CUMIN_02",
        "crop": "Cumin",
        "language": "en",
        "question": "How can I prevent wilt and blight in cumin?",
        "ground_truth": "Use disease-free certified seed with fungicide/Trichoderma seed treatment, follow 3-year crop rotation, avoid excess irrigation or waterlogging, and spray recommended fungicides early.",
    },
    {
        "id": "CUMIN_03",
        "crop": "Cumin",
        "language": "en",
        "question": "What are the symptoms of Alternaria blight in cumin?",
        "ground_truth": "Alternaria blight causes small dark brown necrotic spots on leaves, stems, and umbels that rapidly turn plants blighted/scorched during cloudy humid weather.",
    },
    {
        "id": "CUMIN_04",
        "crop": "Cumin",
        "language": "en",
        "question": "How is powdery mildew in cumin identified and controlled?",
        "ground_truth": "Powdery mildew forms white powdery fungal patches on leaves, stems, and umbels; manage by avoiding dense canopy/excess moisture and applying recommended sulphur or systemic fungicides early.",
    },
    {
        "id": "CUMIN_05",
        "crop": "Cumin",
        "language": "en",
        "question": "How are aphids managed in cumin?",
        "ground_truth": "Monitor umbels for aphid colonies, avoid excess nitrogen, use yellow sticky traps, conserve predators like ladybird beetles, and apply recommended insecticides at threshold.",
    },
    {
        "id": "CUMIN_06",
        "crop": "Cumin",
        "language": "en",
        "question": "What soil pH, drainage, and irrigation practices suit cumin?",
        "ground_truth": "Cumin requires well-drained sandy-loam to loamy soil; avoid waterlogging and heavy late irrigation because high soil moisture worsens wilt and foliar blights.",
    },
    {
        "id": "CUMIN_07",
        "crop": "Cumin",
        "language": "en",
        "question": "What fertilizer recommendations apply to cumin?",
        "ground_truth": "Apply moderate, soil-test-based nitrogen and balanced phosphorus/potassium with organic matter; excessive nitrogen increases succulent foliage prone to blight, powdery mildew, and aphids.",
    },
    {
        "id": "CUMIN_08",
        "crop": "Cumin",
        "language": "en",
        "question": "Why is crop rotation important for cumin Fusarium wilt?",
        "ground_truth": "Fusarium oxysporum f. sp. cumini persists in soil for years, so rotating cumin with non-host crops reduces soil inoculum buildup.",
    },
    {
        "id": "CUMIN_09",
        "crop": "Cumin",
        "language": "gu",
        "question": "જીરુંમાં ચરમી (પાવડરી મિલ્ડ્યુ) અને મોલોમશીનું નિયંત્રણ કેવી રીતે કરવું?",
        "ground_truth": "જીરુંમાં ચરમી માટે ભલામણ કરેલ સલ્ફર કે ફૂગનાશકનો છંટકાવ કરવો અને મોલોમશી માટે વધુ નાઈટ્રોજન ટાળી પીળા સ્ટીકી ટ્રેપ તથા ભલામણ કરેલ કીટનાશકનો ઉપયોગ કરવો.",
    },
    {
        "id": "CUMIN_10",
        "crop": "Cumin",
        "language": "hi",
        "question": "जीरा की फसल में उकठा (विल्ट) और झुलसा रोग से बचाव कैसे करें?",
        "ground_truth": "जीरा में रोगमुक्त प्रमाणित बीज और बीज उपचार अपनाएं, 3 साल का फसल चक्र रखें, अधिक सिंचाई या जल भराव से बचें और शुरुआती लक्षण दिखने पर अनुशंसित फफूंदनाशी का छिड़काव करें।",
    },
    {
        "id": "CUMIN_11",
        "crop": "Cumin",
        "language": "en",
        "question": "Can high soil salinity or EC cause leaf yellowing in cumin?",
        "ground_truth": "Yes, excessive soil salinity (high EC) causes osmotic stress and nutrient lockout leading to stunted growth and yellowing, though it must be confirmed via soil test.",
    },

    # ================= GUAVA (11 cases) =================
    {
        "id": "GUAVA_01",
        "crop": "Guava",
        "language": "en",
        "question": "What is the optimal soil pH and nutrient management for guava?",
        "ground_truth": "Guava grows best in well-drained soil around pH 5.5-7.5; split nutrient applications across the orchard annual nutrient programme, avoid high salinity/EC, and correct deficiencies based on soil testing.",
    },
    {
        "id": "GUAVA_02",
        "crop": "Guava",
        "language": "en",
        "question": "How should fungal leaf diseases and rust in guava be managed?",
        "ground_truth": "Prune and destroy infected twigs/leaves to reduce inoculum, ensure good orchard airflow and drainage, avoid overhead irrigation, and apply recommended fungicides after confirming diagnosis.",
    },
    {
        "id": "GUAVA_03",
        "crop": "Guava",
        "language": "en",
        "question": "What causes Algal Leaf Spot in guava and how is it recognized and managed?",
        "ground_truth": "Algal Leaf Spot in guava is caused by the parasitic alga Cephaleuros (such as C. virescens). It appears as circular or irregular orange, reddish-orange, rust-brown, or grey-green patches on leaves; manage by pruning to improve orchard airflow and applying recommended copper-based sprays where advised.",
    },
    {
        "id": "GUAVA_04",
        "crop": "Guava",
        "language": "en",
        "question": "How is Anthracnose in guava leaves and fruits managed?",
        "ground_truth": "Prune dead twigs, collect fallen infected fruits/leaves, maintain orchard sanitation and spacing for airflow, and spray recommended copper or systemic fungicides.",
    },
    {
        "id": "GUAVA_05",
        "crop": "Guava",
        "language": "en",
        "question": "How do you identify and correct nitrogen or micronutrient deficiency in guava?",
        "ground_truth": "Nitrogen deficiency causes uniform yellowing of older leaves, while zinc/boron deficiencies cause interveinal chlorosis or bronzing; apply split soil-test-based NPK and foliar micronutrients.",
    },
    {
        "id": "GUAVA_06",
        "crop": "Guava",
        "language": "en",
        "question": "What should be done if guava orchard soil has high electrical conductivity or salinity?",
        "ground_truth": "High EC causes salinity lockout that blocks nutrient uptake; halt chemical fertilizers, apply agricultural gypsum and organic compost, and leach excess salts with good drainage.",
    },
    {
        "id": "GUAVA_07",
        "crop": "Guava",
        "language": "en",
        "question": "How are Phosphorus and Potassium deficiencies identified and corrected in guava?",
        "ground_truth": "Phosphorus deficiency causes slow growth, poor root development, and sometimes dark-green or purplish foliage; Potassium deficiency causes yellowing along leaf margins followed by marginal browning or scorching. Correct based on soil testing using balanced NPK, SOP (potassium sulphate) or MOP (muriate of potash, noting chloride caution in saline soils).",
    },
    {
        "id": "GUAVA_08",
        "crop": "Guava",
        "language": "en",
        "question": "Why is pruning and orchard airflow emphasized in guava disease guides?",
        "ground_truth": "Pruning removes infected wood/leaves (lowering inoculum) and opens the canopy for airflow and sunlight, reducing leaf wetness duration needed for fungal spores.",
    },
    {
        "id": "GUAVA_09",
        "crop": "Guava",
        "language": "gu",
        "question": "જામફળના બગીચામાં ખાતર અને રોગ નિયંત્રણ માટે શું કરવું?",
        "ground_truth": "જામફળમાં માટી પરીક્ષણ મુજબ NPK અને સૂક્ષ્મ પોષકતત્વોનું વિભાજિત આયોજન કરો, રોગિષ્ઠ ડાળીઓ-પાન કાપીને નાશ કરો, અને સારો નિતાર તથા હવાની અવરજવર જાળવો.",
    },
    {
        "id": "GUAVA_10",
        "crop": "Guava",
        "language": "hi",
        "question": "अमरूद के पत्तों में रस्ट और पोषक तत्वों की कमी का प्रबंधन कैसे करें?",
        "ground_truth": "अमरूद में संक्रमित पत्तियों की छंटाई करें, बगीचे में हवा का प्रवाह और जल निकासी बनाए रखें, और मिट्टी परीक्षण के आधार पर संतुलित NPK व सूक्ष्म पोषक तत्व दें।",
    },
    {
        "id": "GUAVA_11",
        "crop": "Guava",
        "language": "en",
        "question": "When should chemical fertilizers be applied vs avoided in guava?",
        "ground_truth": "Apply split soil-test-based NPK during active growth stages, but avoid mineral fertilizers when soil EC is above lockout thresholds (>2200 uS/cm) until salts are leached.",
    },

    # ================= PAPAYA (11 cases) =================
    {
        "id": "PAPAYA_01",
        "crop": "Papaya",
        "language": "hi",
        "question": "पपीता के पत्तों पर ब्लैक स्पॉट और रिंगस्पॉट/मोज़ेक का प्रबंधन कैसे करें?",
        "ground_truth": "पपीता में ब्लैक स्पॉट के लिए संक्रमित पुरानी पत्तियों को हटाकर नष्ट करें, बगीचे में हवा का प्रवाह रखें और अनुशंसित फफूंदनाशी का उपयोग करें; मोज़ेक/रिंगस्पॉट के लिए नेट हाउस में पौध तैयार करें, संक्रमित पौधे हटाएं और एफिड वेक्टर नियंत्रित करें।",
    },
    {
        "id": "PAPAYA_02",
        "crop": "Papaya",
        "language": "en",
        "question": "What soil conditions and drainage does papaya require?",
        "ground_truth": "Papaya requires well-drained, fertile soil free from waterlogging, balanced NPK and organic matter, and careful irrigation to prevent root and collar rot.",
    },
    {
        "id": "PAPAYA_03",
        "crop": "Papaya",
        "language": "en",
        "question": "How is Papaya Ringspot Virus (PRSV) spread and managed?",
        "ground_truth": "PRSV causes mosaic, mottling, shoestring leaf distortion, and concentric rings on fruits; it is spread by aphids. Raise seedlings under net protection, rogue infected plants early, and manage aphid vectors.",
    },
    {
        "id": "PAPAYA_04",
        "crop": "Papaya",
        "language": "en",
        "question": "What causes Black Spot in papaya and what are its symptoms and control?",
        "ground_truth": "Black Spot is caused by the fungus Asperisporium caricae, favored by 20-26 C, high humidity, and prolonged leaf wetness. It forms pale-yellow/light-brown spots (2-6 mm) on upper leaf surfaces with distinct black velvety raised spore pustules on the lower surface; remove infected lower leaves, avoid overhead irrigation, and apply recommended fungicides.",
    },
    {
        "id": "PAPAYA_05",
        "crop": "Papaya",
        "language": "en",
        "question": "How is Anthracnose or leaf spot controlled in papaya?",
        "ground_truth": "Remove and destroy spotted older leaves and infected fruits, avoid overhead irrigation, ensure proper spacing, and apply recommended fungicides.",
    },
    {
        "id": "PAPAYA_06",
        "crop": "Papaya",
        "language": "en",
        "question": "How is Papaya Leaf Curl Virus transmitted and prevented?",
        "ground_truth": "Papaya Leaf Curl Virus (PaLCuV, a Begomovirus) causes severe downward or inward curling, crinkling, vein thickening, and brittle reduced leaves. It is transmitted persistently by the silverleaf whitefly (Bemisia tabaci); raise seedlings under insect-proof nets, rogue infected plants early, and control whitefly vectors.",
    },
    {
        "id": "PAPAYA_07",
        "crop": "Papaya",
        "language": "en",
        "question": "What is the recommended fertilizer schedule for papaya?",
        "ground_truth": "Provide regular split applications of balanced NPK along with organic compost/FYM based on soil testing, avoiding waterlogging or excess salinity around the root zone.",
    },
    {
        "id": "PAPAYA_08",
        "crop": "Papaya",
        "language": "en",
        "question": "Why must overhead irrigation be avoided in papaya orchards?",
        "ground_truth": "Overhead irrigation prolongs leaf wetness and splashes fungal spores, worsening foliar leaf spots, anthracnose, and powdery mildew.",
    },
    {
        "id": "PAPAYA_09",
        "crop": "Papaya",
        "language": "gu",
        "question": "પપૈયામાં રિંગ સ્પોટ વાયરસ અને મૂળના સડાથી કેવી રીતે બચવું?",
        "ground_truth": "પપૈયામાં રિંગ સ્પોટ માટે નેટ હાઉસમાં ધરૂ ઉછેરો, ચેપગ્રસ્ત છોડ દૂર કરો અને મોલોમશી (એફિડ) નિયંત્રણ કરો; મૂળના સડા માટે જમીનમાં પાણી ભરાતું અટકાવો અને સારો નિતાર રાખો.",
    },
    {
        "id": "PAPAYA_10",
        "crop": "Papaya",
        "language": "en",
        "question": "What are the symptoms and spread of Bacterial Leaf Blight / Spot in papaya?",
        "ground_truth": "Bacterial Leaf Blight in papaya (associated with Xanthomonas spp. and Erwinia/Pantoea pathogens) begins as small dark-green water-soaked angular lesions bounded by leaf veins near margins and tips, turning dark brown to black and coalescing into necrotic blighted areas; it spreads via rain splash, contaminated pruning tools, and high humidity.",
    },
    {
        "id": "PAPAYA_11",
        "crop": "Papaya",
        "language": "en",
        "question": "What is the ideal soil pH range for growing papaya?",
        "ground_truth": "Papaya grows best in slightly acidic to neutral, well-drained fertile soils (around pH 6.0-7.0) with adequate organic matter.",
    },
]

KNOWLEDGE_PDFS = {
    "Brinjal": "Brinjal_Disease_Soil_Fertilizer_Recommendation_Guide.pdf",
    "Castor": "Castor_Disease_Soil_Fertilizer_Recommendation_Guide.pdf",
    "Cumin": "Cumin_Disease_Soil_Fertilizer_Recommendation_Guide (1).pdf",
    "Guava": "guava_disease_soil_fertilizer_guide.pdf",
    "Papaya": "Papaya_Disease_Soil_Fertilizer_Recommendation_Guide.pdf",
}

# Store the expected source with every golden case so reports remain traceable.
for _case in EVAL_CASES:
    _case["source_pdf"] = KNOWLEDGE_PDFS[_case["crop"]]


def validate_evaluation_corpus(vector_store: VectorStoreService) -> Dict[str, int]:
    """Fail early when the five expected crop PDFs are absent or mis-tagged in Chroma."""
    source_dir = BACKEND_DIR / "data" / "knowledge_sources"
    missing_files = [name for name in KNOWLEDGE_PDFS.values() if not (source_dir / name).is_file()]
    if missing_files:
        raise RuntimeError(f"Evaluation source PDF(s) missing from {source_dir}: {', '.join(missing_files)}")

    expected_hashes = {
        crop: hashlib.sha256((source_dir / name).read_bytes()).hexdigest()
        for crop, name in KNOWLEDGE_PDFS.items()
    }
    indexed = vector_store.collection.get(include=["metadatas"])
    counts: Counter[str] = Counter()
    stale_crops = set()
    for metadata in indexed.get("metadatas", []) or []:
        if not metadata:
            continue
        crop = str(metadata.get("crop") or "").strip().casefold()
        name = str(metadata.get("document_name") or "").strip()
        for expected_crop, expected_name in KNOWLEDGE_PDFS.items():
            if crop == expected_crop.casefold() and name == expected_name:
                if metadata.get("source_sha256") == expected_hashes[expected_crop]:
                    counts[expected_crop] += 1
                else:
                    stale_crops.add(expected_crop)
    missing_indexed = [crop for crop in KNOWLEDGE_PDFS if counts[crop] == 0]
    if missing_indexed:
        raise RuntimeError(
            "RAG evaluation needs indexed chunks from each bundled crop PDF. Missing or wrongly tagged: "
            + ", ".join(missing_indexed)
            + ". Upload/re-index each current PDF with its matching crop metadata, then rerun the evaluation."
        )
    if stale_crops:
        raise RuntimeError(
            "Stale or unverified indexed PDF chunks detected for: "
            + ", ".join(sorted(stale_crops))
            + ". Re-index the current source PDFs before trusting evaluation scores."
        )
    return dict(counts)


def run_llm_as_judge(
    client: OpenAI,
    question: str,
    answer: str,
    ground_truth: str,
    contexts: List[str],
    expected_crop: str,
    expected_lang: str,
) -> Dict[str, Any]:
    """Uses GPT-4o as an independent judge on grounding, crop isolation, actionability, and language."""
    ctx_block = "\n\n".join(f"[Chunk {i+1}] {c}" for i, c in enumerate(contexts))
    prompt = f"""You are a strict RAG Evaluation Judge for an agricultural AI system (AgriAI).
Evaluate the assistant's Answer strictly against the Retrieved Contexts.

Expected Crop: {expected_crop}
Expected Language Code: {expected_lang} (en=English, gu=Gujarati, hi=Hindi)
User Question: {question}
Reference Answer (check its key facts against the source contexts; do not assume it is correct): {ground_truth}

Retrieved Contexts:
{ctx_block}

Assistant Answer:
{answer}

Return a valid JSON object with integer scores 1 to 5 (5 = best) and a short 1-sentence reason:
{{
  "grounding_score": <1-5, 5 means every factual claim is supported by Retrieved Contexts with no hallucination>,
  "reference_support_score": <1-5, 5 means the reference answer's key facts are supported by Retrieved Contexts>,
  "answer_completeness_score": <1-5, 5 means the answer covers the important supported parts of the reference answer>,
  "crop_isolation_score": <1-5, 5 means answer stays strictly on {expected_crop} and never mixes other crops>,
  "actionability_score": <1-5, 5 means helpful, accurate, directly answers the user question>,
  "language_accuracy_score": <1-5, 5 means strictly written in {expected_lang}>,
  "verdict": "PASS only when every score above is at least 4; otherwise FAIL",
  "reason": "<brief 1-sentence justification>"
}}"""

    judge_model = getattr(settings, "JUDGE_MODEL", "gpt-6.2-sol")
    judge_kwargs: Dict[str, Any] = {
        "model": judge_model,
        "messages": [{"role": "user", "content": prompt}],
        "response_format": {"type": "json_object"},
    }
    if not judge_model.lower().startswith(("gpt-5", "gpt-6", "o1", "o3", "o4")):
        judge_kwargs["temperature"] = 0.0

    resp = client.chat.completions.create(**judge_kwargs)
    return json.loads(resp.choices[0].message.content)


def run_ragas_evaluation(records: List[Dict[str, Any]]) -> Dict[str, Any]:
    """Runs RAGAS metrics (faithfulness, answer_relevancy, context_precision, context_recall)."""
    from ragas import evaluate, RunConfig
    from ragas.llms import LangchainLLMWrapper
    from ragas.embeddings import LangchainEmbeddingsWrapper

    try:
        from ragas.metrics import (
            Faithfulness,
            ResponseRelevancy,
            LLMContextPrecisionWithReference,
            LLMContextRecall,
        )
        metrics = [
            Faithfulness(),
            ResponseRelevancy(),
            LLMContextPrecisionWithReference(),
            LLMContextRecall(),
        ]
    except ImportError:
        from ragas.metrics import (
            faithfulness,
            answer_relevancy,
            context_precision,
            context_recall,
        )
        metrics = [faithfulness, answer_relevancy, context_precision, context_recall]

    eval_dataset = Dataset.from_dict(
        {
            "question": [r["question"] for r in records],
            "answer": [r["answer"] for r in records],
            "contexts": [r["contexts"] for r in records],
            "ground_truth": [r["ground_truth"] for r in records],
            "user_input": [r["question"] for r in records],
            "response": [r["answer"] for r in records],
            "retrieved_contexts": [r["contexts"] for r in records],
            "reference": [r["ground_truth"] for r in records],
        }
    )

    # RAGAS internally sends `n=3` and `temperature=0.0`, which gpt-6* models reject.
    # Use gpt-4o-mini for RAGAS metric scoring while keeping gpt-6.2-sol for LLM-as-a-Judge.
    ragas_llm_model = "gpt-4o-mini"
    judge_llm = LangchainLLMWrapper(
        ChatOpenAI(model=ragas_llm_model, api_key=settings.OPENAI_API_KEY, temperature=0.0)
    )
    judge_emb = LangchainEmbeddingsWrapper(
        OpenAIEmbeddings(model="text-embedding-3-small", api_key=settings.OPENAI_API_KEY)
    )

    result = evaluate(
        dataset=eval_dataset,
        metrics=metrics,
        llm=judge_llm,
        embeddings=judge_emb,
        run_config=RunConfig(max_workers=8, timeout=120),
    )
    df = result.to_pandas()
    return {
        "summary": result._repr_dict if hasattr(result, "_repr_dict") else {},
        "per_case": df.to_dict(orient="records"),
    }


def _eval_single_case(
    idx: int,
    case: Dict[str, str],
    emb_svc: MultilingualEmbeddingService,
    vs: VectorStoreService,
    llm_svc: OpenAILLMService,
    judge_client: OpenAI,
) -> Dict[str, Any]:
    q = case["question"]
    detected_lang = LanguageService.detect_language(q)
    extracted_crop = IntentService.extract_crop(q) or case["crop"]
    intent = IntentService.classify_intent(q, has_diagnosis=False, has_crop=True)

    q_vec = emb_svc.embed_query(q)
    raw_hits = vs.search(
        query_embedding=q_vec,
        top_k=settings.TOP_K,
        similarity_threshold=settings.SIMILARITY_THRESHOLD,
        crop_filter=extracted_crop,
        query_text=q,
    )
    filtered_hits = ChatOrchestrationService._filter_rag_by_crop(raw_hits, extracted_crop)
    contexts = [h["text"] for h in filtered_hits if h.get("text")]
    returned_crops = sorted({(h.get("metadata") or {}).get("crop", "Unknown") for h in filtered_hits})
    cosine_scores = [h["score"] for h in filtered_hits if h.get("score_type") == "cosine_similarity"]
    avg_score = round(sum(cosine_scores) / len(cosine_scores), 4) if cosine_scores else 0.0

    answer = llm_svc.generate(
        intent=intent,
        user_message=q,
        language=detected_lang,
        agri_context={"crop": extracted_crop},
        rag_context=filtered_hits,
        conversation_history=[],
        warnings=[],
    )

    judge = run_llm_as_judge(
        client=judge_client,
        question=q,
        answer=answer,
        ground_truth=case["ground_truth"],
        contexts=contexts,
        expected_crop=case["crop"],
        expected_lang=case["language"],
    )

    return {
        "idx": idx,
        "record": {
            "id": case["id"],
            "crop": case["crop"],
            "detected_crop": extracted_crop,
            "language": detected_lang,
            "intent": intent,
            "question": q,
            "answer": answer,
            "contexts": contexts,
            "ground_truth": case["ground_truth"],
            "source_pdf": case["source_pdf"],
            "hits": len(filtered_hits),
            "cosine_hit_count": len(cosine_scores),
            "retrieved_sources": sorted({
                str((h.get("metadata") or {}).get("document_name") or "Unknown")
                for h in filtered_hits
            }),
            "returned_crops": returned_crops,
            "avg_retrieval_score": avg_score,
        },
        "judge": {"id": case["id"], **judge},
    }


def select_fast_cases(cases: List[Dict[str, str]], per_crop: int = 5) -> List[Dict[str, str]]:
    """Selects a balanced per-crop subset (default 5/crop = 25 cases) for fast tuning runs."""
    selected: List[Dict[str, str]] = []
    for crop_name in ["Brinjal", "Castor", "Cumin", "Guava", "Papaya"]:
        crop_cases = [c for c in cases if c["crop"] == crop_name]
        gu = [c for c in crop_cases if c["language"] == "gu"][:1]
        hi = [c for c in crop_cases if c["language"] == "hi"][:1]
        en = [c for c in crop_cases if c["language"] == "en"][: max(0, per_crop - len(gu) - len(hi))]
        selected.extend(en + gu + hi)
    return selected


def main():
    parser = argparse.ArgumentParser(description="AgriAI RAG Evaluation Suite")
    parser.add_argument("--fast", action="store_true", help="Run balanced 25-case subset (5 per crop)")
    parser.add_argument("--judge-only", action="store_true", help="Skip RAGAS and run only LLM-as-a-Judge")
    args = parser.parse_args()

    if not settings.OPENAI_API_KEY:
        raise RuntimeError("OPENAI_API_KEY is not configured in backend/.env")

    active_cases = select_fast_cases(EVAL_CASES, per_crop=5) if args.fast else EVAL_CASES
    total = len(active_cases)
    print(f"Initializing AgriAI RAG pipeline for {total} test cases (Embedding + ChromaDB/FAISS + {settings.OPENAI_MODEL})...")
    emb_svc = MultilingualEmbeddingService()
    vs = VectorStoreService()
    indexed_chunks_by_crop = validate_evaluation_corpus(vs)
    print("Verified indexed PDF chunks by crop:", json.dumps(indexed_chunks_by_crop))
    llm_svc = OpenAILLMService()
    judge_client = OpenAI(api_key=settings.OPENAI_API_KEY)

    # Pre-warm embedding model before parallel calls
    emb_svc.embed_query("warm up")

    results_by_idx: Dict[int, Dict[str, Any]] = {}
    with ThreadPoolExecutor(max_workers=6) as pool:
        futures = [
            pool.submit(_eval_single_case, i, case, emb_svc, vs, llm_svc, judge_client)
            for i, case in enumerate(active_cases)
        ]
        completed = 0
        for fut in as_completed(futures):
            res = fut.result()
            results_by_idx[res["idx"]] = res
            completed += 1
            rec = res["record"]
            j = res["judge"]
            print(
                f"[{completed}/{total}] {rec['id']} | crop={rec['detected_crop']} lang={rec['language']} "
                f"hits={rec['hits']} avg_sim={rec['avg_retrieval_score']} | "
                f"Judge={j['verdict']} (G={j['grounding_score']}, C={j['crop_isolation_score']}, "
                f"A={j['actionability_score']}, L={j['language_accuracy_score']})"
            )

    eval_records = [results_by_idx[i]["record"] for i in range(total)]
    judge_results = [results_by_idx[i]["judge"] for i in range(total)]

    if args.judge_only:
        ragas_out = {"summary": {}, "per_case": []}
        print("\nSkipping RAGAS (--judge-only enabled).")
    else:
        print(f"\nRunning RAGAS evaluation metrics across {total} test cases...")
        ragas_out = run_ragas_evaluation(eval_records)
        print("RAGAS Summary:", ragas_out["summary"])

    n = len(judge_results)
    judge_summary = {
        "total_cases": n,
        "avg_grounding": round(sum(j["grounding_score"] for j in judge_results) / n, 2),
        "avg_reference_support": round(sum(j["reference_support_score"] for j in judge_results) / n, 2),
        "avg_answer_completeness": round(sum(j["answer_completeness_score"] for j in judge_results) / n, 2),
        "avg_crop_isolation": round(sum(j["crop_isolation_score"] for j in judge_results) / n, 2),
        "avg_actionability": round(sum(j["actionability_score"] for j in judge_results) / n, 2),
        "avg_language_accuracy": round(sum(j["language_accuracy_score"] for j in judge_results) / n, 2),
        "pass_count": sum(1 for j in judge_results if j["verdict"] == "PASS"),
        "pass_rate": round(sum(1 for j in judge_results if j["verdict"] == "PASS") / n * 100, 1),
    }

    # Per-crop breakdown
    per_crop: Dict[str, Dict[str, Any]] = {}
    for crop_name in ["Brinjal", "Castor", "Cumin", "Guava", "Papaya"]:
        c_recs = [r for r in eval_records if r["crop"] == crop_name]
        c_judges = [j for r, j in zip(eval_records, judge_results) if r["crop"] == crop_name]
        cn = len(c_recs)
        per_crop[crop_name] = {
            "cases": cn,
            "avg_hits": round(sum(r["hits"] for r in c_recs) / cn, 2),
            "avg_similarity": round(sum(r["avg_retrieval_score"] for r in c_recs) / cn, 4),
            "crop_isolation_pct": round(
                sum(1 for r in c_recs if r["returned_crops"] == [crop_name]) / cn * 100, 1
            ),
            "judge_pass_rate": round(sum(1 for j in c_judges if j["verdict"] == "PASS") / cn * 100, 1),
            "avg_grounding": round(sum(j["grounding_score"] for j in c_judges) / cn, 2),
            "avg_reference_support": round(sum(j["reference_support_score"] for j in c_judges) / cn, 2),
            "avg_answer_completeness": round(sum(j["answer_completeness_score"] for j in c_judges) / cn, 2),
        }

    report_data = {
        "timestamp": datetime.datetime.now().isoformat(),
        "rag_config": {
            "embedding_model": settings.EMBEDDING_MODEL,
            "llm_model": settings.OPENAI_MODEL,
            "chunk_size": settings.CHUNK_SIZE,
            "chunk_overlap": settings.CHUNK_OVERLAP,
            "top_k": settings.TOP_K,
            "similarity_threshold": settings.SIMILARITY_THRESHOLD,
            "total_vectors": vs.faiss_index.ntotal if vs.faiss_index else 0,
            "verified_chunks_by_crop": indexed_chunks_by_crop,
        },
        "ragas_summary": ragas_out["summary"],
        "llm_judge_summary": judge_summary,
        "per_crop_summary": per_crop,
        "cases": [
            {
                **{k: v for k, v in rec.items() if k != "contexts"},
                "context_count": len(rec["contexts"]),
                "retrieved_contexts": rec["contexts"],
                "llm_judge": j,
            }
            for rec, j in zip(eval_records, judge_results)
        ],
        "ragas_per_case": ragas_out["per_case"],
    }

    out_json = settings.REPORTS_DIR / "rag_evaluation_report.json"
    out_json.write_text(json.dumps(report_data, indent=2, ensure_ascii=False, default=str), encoding="utf-8")
    print(f"\nSaved JSON evaluation report to: {out_json}")
    print("LLM-as-a-Judge Summary:", judge_summary)
    print("Per-Crop Summary:", json.dumps(per_crop, indent=2))


if __name__ == "__main__":
    main()
