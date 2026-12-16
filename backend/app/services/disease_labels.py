"""Mappings between stable CNN class IDs and farmer/PDF-friendly terms."""

DISEASE_DISPLAY_NAMES = {
    "Guava_Healthy": "Healthy",
    "Guava_algal_leaf_spot": "Algal leaf spot",
    "Guava_anthrecnose": "Anthracnose",
    "Guava_Fungal infection": "Fungal infection",
    "Guava_Magnesium": "Magnesium deficiency",
    "Guava_Nitrogen": "Nitrogen deficiency",
    "Guava_phosphorus": "Phosphorus deficiency",
    "Guava_pottasium": "Potassium deficiency",
    "Guava_Rust_fungal": "Fungal rust",
    "Papaya_Healthy": "Healthy",
    "Papaya_Anthracnose _ Cercospora": "Anthracnose / Cercospora leaf spot",
    "Papaya_Bacterial Leaf Spot": "Bacterial leaf spot",
    "Papaya_blackspot": "Black spot",
    "Papaya_Leaf_curl_viral_diseases": "Leaf curl virus",
    "Papaya_magnesiuam": "Magnesium deficiency",
    "Papaya_Mosaic": "Mosaic / ringspot virus",
    "Papaya_Nitrogen": "Nitrogen deficiency",
    "Papaya_Pottasium": "Potassium deficiency",
    "Brinjal_Healthy": "Healthy",
    "Brinjal_Early_Leaf_spot": "Early leaf spot",
    "Brinjal_Eggplant Wilt Disease": "Fusarium / bacterial wilt",
    "Brinjal_Leaf_curl": "Leaf curl virus",
    "Brinjal_Little_leaf": "Little leaf",
    "Brinjal_Magnessium": "Magnesium deficiency",
    "Brinjal_Mosaic": "Mosaic virus",
    "Brinjal_Nitrogen": "Nitrogen deficiency",
    "Brinjal_pest_damage": "Pest damage",
    "Brinjal_Pottasium": "Potassium deficiency",
    "Castor_Healthy": "Healthy",
    "Castor_Alternia Leaf Blight": "Alternaria leaf blight",
    "Castor_Bacterial Leaf Blight": "Bacterial leaf spot",
    "Castor_Cercospera Leaf Spot": "Cercospora leaf spot",
    "Castor_Peast_disease": "Pest damage",
    "Castor_Pottassium": "Potassium deficiency",
    "Castor_Wilt": "Fusarium wilt",
    "Cumin_Healthy": "Healthy",
    "Cumin_Alternatia Blight": "Alternaria blight",
    "Cumin_insect_infection": "Insect damage",
    "Cumin_Powdery_Mildew": "Powdery mildew",
    "Cumin_Wilt": "Fusarium wilt",
}


def disease_pdf_terms(class_label: str) -> str:
    """Return a readable disease phrase suitable for a PDF retrieval query."""
    return DISEASE_DISPLAY_NAMES.get(class_label, class_label.replace("_", " ")).strip()
