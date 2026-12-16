"""Curated, non-chemical crop calendar and pest-monitoring guidance."""

from __future__ import annotations

from datetime import date, datetime
from typing import Any
from zoneinfo import ZoneInfo

_LANGUAGES = {"en", "gu", "hi"}

_COPY = {
    "en": {
        "months": ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"],
        "region": "Season dates vary by district, variety, and rainfall. Treat this as a planning guide and confirm timing with your local agricultural extension office.",
        "season": "Typical crop window",
        "current": "Current month",
        "activity": "Current planning note",
        "calendar": "Crop calendar",
        "pest": "Pest and disease monitoring",
        "weekly": "Inspect the crop weekly. Check both sides of leaves, new growth, stems, and developing fruit. Record symptoms and confirm a diagnosis before treatment.",
        "no_crop": "Add a supported crop to your profile to see a personalized calendar and monitoring guide.",
        "not_found": "That crop is not in your saved crop list. Update your profile to see its guidance.",
        "guava_name": "Guava", "papaya_name": "Papaya", "brinjal_name": "Brinjal", "castor_name": "Castor", "cumin_name": "Cumin",
        "guava_note": "Monitor rainy-season fruit for fruit-fly damage, keep tree basins drained, and collect fallen or affected fruit. Guava may have more than one fruiting season; record local flowering and harvest dates.",
        "papaya_note": "Papaya timing follows planting date and local conditions. Record planting and flowering dates; keep drainage clear and inspect young leaves and fruit regularly.",
        "brinjal_note": "Brinjal can be grown in more than one season. Follow the local nursery and transplanting window; continue scouting shoots and fruit through flowering and harvest.",
        "castor_note": "Use the sowing window advised for your district and rainfall. Check drainage after heavy rain and inspect young plants for leaf-feeding caterpillars.",
        "cumin_note": "ICAR's Rabi advisory gives a general sowing window from the second half of October to early November. Confirm the current recommendation for your district and variety.",
        "guava_pest": "Fruit fly and fruit rot", "guava_signs": "Look for puncture marks, soft or discoloured fruit, premature fruit drop, or rotting fruit.", "guava_action": "Collect and safely dispose of fallen or affected fruit. Prevent standing water around tree basins and ask a local expert if damage spreads.",
        "papaya_pest": "Papaya mealybug and leaf symptoms", "papaya_signs": "Look for white cottony clusters on stems or leaves, sticky residue, curling, or yellowing.", "papaya_action": "Inspect nearby plants, keep the area free of weeds, and seek local expert confirmation before treatment.",
        "brinjal_pest": "Shoot and fruit borer", "brinjal_signs": "Look for wilted shoot tips, entry holes, frass, or damaged fruit.", "brinjal_action": "Remove and safely dispose of visibly infested shoots and fruit. Continue scouting and confirm next steps with local extension advice.",
        "castor_pest": "Semilooper and leaf-feeding caterpillars", "castor_signs": "Look for irregular leaf loss, larvae, and fresh feeding marks, especially on young growth.", "castor_action": "Scout regularly, remove visible larvae where practical, and clear crop residues after harvest.",
        "cumin_pest": "Thrips and wilt/blight symptoms", "cumin_signs": "Inspect growing tips and leaf undersides for tiny insects, distortion, spots, or uneven wilting.", "cumin_action": "Record affected patches, avoid moving soil from affected areas, and seek a local diagnosis before treatment.",
        "calendar_sources": "Crop timing sources",
        "guava_source": "ICAR Kharif Agro-Advisory 2025 — Guava",
        "papaya_source": "ICAR — Papaya mealybug programme",
        "brinjal_source": "ICAR Kharif Agro-Advisory 2025 — Brinjal",
        "castor_source": "ICAR Kharif Agro-Advisory 2025 — Castor",
        "cumin_source": "ICAR Rabi Agro-Advisory — Cumin",
        "month_sowing": "Sowing / establishment window", "month_growth": "Crop growth and scouting", "month_harvest": "Maturity / harvest planning", "month_orchard": "Orchard monitoring", "month_general": "Crop monitoring and local planning",
    },
    "gu": {
        "months": ["જાન્યુઆરી", "ફેબ્રુઆરી", "માર્ચ", "એપ્રિલ", "મે", "જૂન", "જુલાઈ", "ઑગસ્ટ", "સપ્ટેમ્બર", "ઑક્ટોબર", "નવેમ્બર", "ડિસેમ્બર"],
        "region": "ઋતુનો સમય જિલ્લો, જાત અને વરસાદ પ્રમાણે બદલાય છે. આ આયોજન માટેનું માર્ગદર્શન છે; સ્થાનિક કૃષિ વિસ્તરણ કચેરીની સલાહથી સમયની પુષ્ટિ કરો.",
        "season": "સામાન્ય પાક સમયગાળો", "current": "ચાલુ મહિનો", "activity": "ચાલુ આયોજન નોંધ", "calendar": "પાક કેલેન્ડર", "pest": "જીવાત અને રોગની તપાસ",
        "weekly": "દર અઠવાડિયે પાક તપાસો. પાંદડાંની બંને બાજુ, નવા અંકુર, થડ અને વિકસતા ફળ જુઓ. લક્ષણો નોંધો અને ઉપચાર પહેલાં નિદાનની પુષ્ટિ કરો.",
        "no_crop": "વ્યક્તિગત કેલેન્ડર અને તપાસ માર્ગદર્શન માટે પ્રોફાઇલમાં સમર્થિત પાક ઉમેરો.", "not_found": "આ પાક તમારી સાચવેલી પાક યાદીમાં નથી. માર્ગદર્શન માટે પ્રોફાઇલ સુધારો.",
        "guava_name": "જામફળ", "papaya_name": "પપૈયું", "brinjal_name": "રીંગણ", "castor_name": "એરંડા", "cumin_name": "જીરું",
        "guava_note": "ચોમાસાના ફળમાં ફળમાખીનું નુકસાન તપાસો, ઝાડના થડ પાસે પાણી ભરાવા ન દો અને પડેલાં અથવા અસરગ્રસ્ત ફળ ભેગાં કરો. ફૂલ અને કાપણીની સ્થાનિક તારીખ નોંધો.",
        "papaya_note": "પપૈયાનો સમય વાવેતરની તારીખ અને સ્થાનિક પરિસ્થિતિ પર આધારિત છે. વાવેતર અને ફૂલની તારીખ નોંધો; નિકાલ ખુલ્લો રાખો અને નવા પાંદડાં તથા ફળની તપાસ કરો.",
        "brinjal_note": "રીંગણ એકથી વધુ ઋતુમાં ઉગાડી શકાય છે. સ્થાનિક રોપણી સમય અનુસરો અને ફૂલ તથા કાપણી દરમિયાન ડાળી અને ફળની તપાસ કરો.",
        "castor_note": "તમારા જિલ્લા અને વરસાદ પ્રમાણે સૂચવેલો વાવણી સમય અનુસરો. ભારે વરસાદ પછી પાણીનો નિકાલ તપાસો અને નાના છોડ પર પાંદડાં ખાનાર ઇયળ જુઓ.",
        "cumin_note": "ICARની રવિ સલાહમાં સામાન્ય રીતે ઑક્ટોબરના બીજા પખવાડિયાથી નવેમ્બરની શરૂઆત સુધી વાવણી જણાવાય છે. તમારા જિલ્લા અને જાત માટે હાલની સલાહ તપાસો.",
        "guava_pest": "ફળમાખી અને ફળનો સડો", "guava_signs": "ફળ પર ડંખના નિશાન, નરમ/રંગ બદલાયેલાં ફળ, વહેલાં પડતાં ફળ અથવા સડેલું ફળ જુઓ.", "guava_action": "પડેલાં અથવા અસરગ્રસ્ત ફળ ભેગાં કરી સુરક્ષિત રીતે નિકાલ કરો. થડ પાસે પાણી ભરાવા ન દો; નુકસાન વધે તો સ્થાનિક નિષ્ણાતને પૂછો.",
        "papaya_pest": "પપૈયાની મિલીબગ અને પાંદડાંનાં લક્ષણો", "papaya_signs": "થડ અથવા પાંદડાં પર સફેદ કપાસ જેવા જૂથ, ચીકાશ, વળાંક અથવા પીળાશ તપાસો.", "papaya_action": "નજીકના છોડ તપાસો, નીંદણ દૂર રાખો અને ઉપચાર પહેલાં સ્થાનિક નિષ્ણાતની સલાહ લો.",
        "brinjal_pest": "ડાળી અને ફળનો ઇયળ", "brinjal_signs": "કુમળા ટોચના ભાગ સુકાવા, છિદ્ર, કીડાનો ભૂકો અથવા નુકસાનગ્રસ્ત ફળ જુઓ.", "brinjal_action": "દેખીતી રીતે ઉપદ્રવગ્રસ્ત ડાળી અને ફળ દૂર કરી સુરક્ષિત રીતે નિકાલ કરો. તપાસ ચાલુ રાખો અને સ્થાનિક સલાહ લો.",
        "castor_pest": "સેમીલૂપર અને પાંદડાં ખાનાર ઇયળ", "castor_signs": "ખાસ કરીને નવા અંકુર પર અનિયમિત પાંદડાંનું નુકસાન, ઇયળ અને તાજા ખાવાના નિશાન જુઓ.", "castor_action": "નિયમિત તપાસો, શક્ય હોય ત્યાં દેખાતી ઇયળ દૂર કરો અને કાપણી પછી પાકના અવશેષ સાફ કરો.",
        "cumin_pest": "થ્રિપ્સ અને સુકારો/ઝાળનાં લક્ષણો", "cumin_signs": "નવા અંકુર અને પાંદડાંની નીચે નાના જીવાત, વિકૃતિ, ડાઘ અથવા અસમાન સુકારો તપાસો.", "cumin_action": "અસરગ્રસ્ત વિસ્તાર નોંધો, ત્યાંની માટી બીજી જગ્યાએ ન ખસેડો અને ઉપચાર પહેલાં સ્થાનિક નિદાન લો.",
        "calendar_sources": "પાક સમયના સ્ત્રોત", "guava_source": "ICAR ખરીફ કૃષિ સલાહ 2025 — જામફળ", "papaya_source": "ICAR — પપૈયા મિલીબગ કાર્યક્રમ", "brinjal_source": "ICAR ખરીફ કૃષિ સલાહ 2025 — રીંગણ", "castor_source": "ICAR ખરીફ કૃષિ સલાહ 2025 — એરંડા", "cumin_source": "ICAR રવિ કૃષિ સલાહ — જીરું",
        "month_sowing": "વાવણી / સ્થાપન સમય", "month_growth": "પાક વૃદ્ધિ અને તપાસ", "month_harvest": "પરિપક્વતા / કાપણી આયોજન", "month_orchard": "વાડીની તપાસ", "month_general": "પાક તપાસ અને સ્થાનિક આયોજન",
    },
    "hi": {
        "months": ["जनवरी", "फ़रवरी", "मार्च", "अप्रैल", "मई", "जून", "जुलाई", "अगस्त", "सितंबर", "अक्टूबर", "नवंबर", "दिसंबर"],
        "region": "मौसम का समय ज़िले, किस्म और वर्षा के अनुसार बदलता है। यह योजना बनाने का मार्गदर्शन है; स्थानीय कृषि विस्तार कार्यालय से समय की पुष्टि करें।",
        "season": "सामान्य फसल अवधि", "current": "वर्तमान महीना", "activity": "वर्तमान योजना नोट", "calendar": "फसल कैलेंडर", "pest": "कीट और रोग निगरानी",
        "weekly": "हर सप्ताह फसल देखें। पत्तियों के दोनों ओर, नई बढ़त, तने और विकसित होते फल जाँचें। लक्षण लिखें और उपचार से पहले निदान की पुष्टि करें।",
        "no_crop": "व्यक्तिगत कैलेंडर और निगरानी मार्गदर्शन के लिए प्रोफ़ाइल में समर्थित फसल जोड़ें।", "not_found": "यह फसल आपकी सहेजी गई सूची में नहीं है। मार्गदर्शन के लिए प्रोफ़ाइल अपडेट करें।",
        "guava_name": "अमरूद", "papaya_name": "पपीता", "brinjal_name": "बैंगन", "castor_name": "अरंडी", "cumin_name": "जीरा",
        "guava_note": "बरसाती फलों में फल-मक्खी का नुकसान देखें, पेड़ के थाले में पानी न रुकने दें और गिरे या प्रभावित फल इकट्ठा करें। स्थानीय फूल और कटाई की तारीखें लिखें।",
        "papaya_note": "पपीते का समय रोपाई की तारीख और स्थानीय परिस्थितियों पर निर्भर है। रोपाई और फूल की तारीख लिखें; जल निकासी रखें और नई पत्तियों व फलों की जाँच करें।",
        "brinjal_note": "बैंगन एक से अधिक मौसम में उगाया जा सकता है। स्थानीय रोपाई समय अपनाएँ और फूल व कटाई के दौरान टहनियों तथा फलों की जाँच करें।",
        "castor_note": "अपने ज़िले और वर्षा के अनुसार सुझाया गया बुवाई समय अपनाएँ। तेज बारिश के बाद जल निकासी जाँचें और छोटे पौधों पर पत्ती खाने वाली इल्ली देखें।",
        "cumin_note": "ICAR की रबी सलाह में सामान्य बुवाई समय अक्टूबर के दूसरे पखवाड़े से नवंबर की शुरुआत तक बताया गया है। अपने ज़िले और किस्म के लिए वर्तमान सलाह जाँचें।",
        "guava_pest": "फल मक्खी और फल सड़न", "guava_signs": "फलों पर छेद, नरम या रंग बदले फल, समय से पहले गिरना या सड़न देखें।", "guava_action": "गिरे या प्रभावित फल इकट्ठा कर सुरक्षित तरीके से हटाएँ। पेड़ के थाले में पानी न रुकने दें; नुकसान बढ़े तो स्थानीय विशेषज्ञ से पूछें।",
        "papaya_pest": "पपीता मिलीबग और पत्ती के लक्षण", "papaya_signs": "तनों या पत्तियों पर सफेद रूई जैसे गुच्छे, चिपचिपापन, मुड़ना या पीलापन देखें।", "papaya_action": "पास के पौधों की जाँच करें, खरपतवार हटाएँ और उपचार से पहले स्थानीय विशेषज्ञ से पुष्टि करें।",
        "brinjal_pest": "तना और फल छेदक", "brinjal_signs": "मुरझाई टहनियों के सिरे, छेद, कीट-मल या खराब फल देखें।", "brinjal_action": "दिखाई देने वाली प्रभावित टहनियाँ और फल हटाकर सुरक्षित तरीके से नष्ट करें। निगरानी जारी रखें और स्थानीय कृषि सलाह लें।",
        "castor_pest": "सेमीलूपर और पत्ती खाने वाली इल्ली", "castor_signs": "खासकर नई बढ़त पर अनियमित पत्ती क्षति, इल्ली और खाने के ताज़ा निशान देखें।", "castor_action": "नियमित निगरानी करें, संभव हो तो दिखने वाली इल्ली हटाएँ और कटाई के बाद फसल अवशेष साफ करें।",
        "cumin_pest": "थ्रिप्स और उकठा/झुलसा के लक्षण", "cumin_signs": "नई बढ़त और पत्तियों की निचली सतह पर छोटे कीट, विकृति, धब्बे या असमान मुरझाना देखें।", "cumin_action": "प्रभावित हिस्से दर्ज करें, वहाँ की मिट्टी दूसरी जगह न ले जाएँ और उपचार से पहले स्थानीय निदान लें।",
        "calendar_sources": "फसल समय के स्रोत", "guava_source": "ICAR खरीफ कृषि सलाह 2025 — अमरूद", "papaya_source": "ICAR — पपीता मिलीबग कार्यक्रम", "brinjal_source": "ICAR खरीफ कृषि सलाह 2025 — बैंगन", "castor_source": "ICAR खरीफ कृषि सलाह 2025 — अरंडी", "cumin_source": "ICAR रबी कृषि सलाह — जीरा",
        "month_sowing": "बुवाई / स्थापना अवधि", "month_growth": "फसल वृद्धि और निगरानी", "month_harvest": "परिपक्वता / कटाई योजना", "month_orchard": "बाग की निगरानी", "month_general": "फसल निगरानी और स्थानीय योजना",
    },
}

_CROPS: dict[str, dict[str, Any]] = {
    "guava": {"name_key": "guava_name", "note_key": "guava_note", "pest_key": "guava_pest", "signs_key": "guava_signs", "action_key": "guava_action", "source_key": "guava_source", "source": "https://www.icar.gov.in/sites/default/files/Circulars/ICAR-En-Kharif-Agro-Advisories-for-Farmers-2025.pdf", "active_months": list(range(1, 13)), "sowing_months": [], "harvest_months": [1, 2, 3, 10, 11, 12]},
    "papaya": {"name_key": "papaya_name", "note_key": "papaya_note", "pest_key": "papaya_pest", "signs_key": "papaya_signs", "action_key": "papaya_action", "source_key": "papaya_source", "source": "https://icar.gov.in/en/node/5228", "active_months": list(range(1, 13)), "sowing_months": [], "harvest_months": []},
    "brinjal": {"name_key": "brinjal_name", "note_key": "brinjal_note", "pest_key": "brinjal_pest", "signs_key": "brinjal_signs", "action_key": "brinjal_action", "source_key": "brinjal_source", "source": "https://www.icar.gov.in/sites/default/files/Circulars/ICAR%20En-Kharif%20Agro-Advisories%20for%20Farmers%202025.pdf", "active_months": list(range(1, 13)), "sowing_months": [], "harvest_months": []},
    "castor": {"name_key": "castor_name", "note_key": "castor_note", "pest_key": "castor_pest", "signs_key": "castor_signs", "action_key": "castor_action", "source_key": "castor_source", "source": "https://www.icar.org.in/sites/default/files/Circulars/ICAR%20En-Kharif%20Agro-Advisories%20for%20Farmers%202025.pdf", "active_months": list(range(7, 13)) + list(range(1, 4)), "sowing_months": [7, 8], "harvest_months": [12, 1, 2, 3]},
    "cumin": {"name_key": "cumin_name", "note_key": "cumin_note", "pest_key": "cumin_pest", "signs_key": "cumin_signs", "action_key": "cumin_action", "source_key": "cumin_source", "source": "https://icar.org.in/sites/default/files/inline-files/Rabi-Agro-Advisory-2021-22.pdf", "active_months": [10, 11, 12, 1, 2, 3], "sowing_months": [10, 11], "harvest_months": [3]},
}


class FarmGuidanceService:
    @staticmethod
    def normalize_language(language: str | None) -> str:
        normalized = (language or "en").lower().split("-")[0]
        return normalized if normalized in _LANGUAGES else "en"

    @staticmethod
    def parse_crops(value: Any) -> list[str]:
        values = value if isinstance(value, (list, tuple)) else str(value or "").split(",")
        crops: list[str] = []
        seen: set[str] = set()
        for value in values:
            key = str(value).strip().casefold()
            if key in _CROPS and key not in seen:
                seen.add(key)
                crops.append(key.title())
        return crops

    def build(
        self,
        *,
        crops: Any,
        language: str | None,
        selected_crop: str | None = None,
        today: date | None = None,
    ) -> dict[str, Any]:
        lang = self.normalize_language(language)
        words = _COPY[lang]
        crop_list = self.parse_crops(crops)
        matched_crop = next((crop for crop in crop_list if crop.casefold() == (selected_crop or "").casefold()), None)
        selected = matched_crop
        if selected is None and crop_list:
            selected = crop_list[0]
        current_date = today or datetime.now(ZoneInfo("Asia/Kolkata")).date()
        result: dict[str, Any] = {
            "language": lang,
            "crops": [{"key": crop.casefold(), "name": words[f"{crop.casefold()}_name"]} for crop in crop_list],
            "selected_crop": selected.casefold() if selected else None,
            "calendar": self._calendar(selected, current_date, lang),
            "pest_guidance": self._pests(selected, lang),
            "notice": words["no_crop"] if not crop_list else None,
        }
        if selected_crop and not matched_crop:
            result["selection_error"] = words["not_found"]
        return result

    @staticmethod
    def _calendar(crop: str | None, today: date, language: str) -> dict[str, Any] | None:
        if not crop:
            return None
        words = _COPY[language]
        config = _CROPS[crop.casefold()]
        current_month = today.month
        months = []
        for number in range(1, 13):
            if number in config["sowing_months"]:
                phase = "month_sowing"
            elif number in config["harvest_months"]:
                phase = "month_harvest"
            elif number in config["active_months"]:
                phase = "month_growth"
            else:
                phase = "month_general"
            months.append({
                "month": number,
                "name": words["months"][number - 1],
                "phase": words[phase],
                "is_current": number == current_month,
                "is_active": number in config["active_months"],
            })
        return {
            "title": words["calendar"],
            "crop": words[config["name_key"]],
            "current_month": current_month,
            "current_month_name": words["months"][current_month - 1],
            "current_note": words[config["note_key"]],
            "season_label": words["season"],
            "months": months,
            "region_note": words["region"],
            "source_label": words[config["source_key"]],
            "source_url": config["source"],
        }

    @staticmethod
    def _pests(crop: str | None, language: str) -> dict[str, Any] | None:
        if not crop:
            return None
        words = _COPY[language]
        config = _CROPS[crop.casefold()]
        return {
            "title": words["pest"],
            "crop": words[config["name_key"]],
            "weekly_check": words["weekly"],
            "items": [{
                "name": words[config["pest_key"]],
                "signs": words[config["signs_key"]],
                "action": words[config["action_key"]],
            }],
            "source_label": words[config["source_key"]],
            "source_url": config["source"],
        }
