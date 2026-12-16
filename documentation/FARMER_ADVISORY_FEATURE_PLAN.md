# AgriAI Farmer Advisory Features: Implementation Plan

## Goal

Build on the farmer profile and diagnostic features already in AgriAI to provide useful, location-aware guidance for the farmer's selected crops. The first release will add a dashboard Farm Planner with local weather information, a crop calendar, pest guidance, and English, Gujarati, and Hindi text selected from the farmer's saved language preference.

This document tracks the implementation plan and current status. The initial crop calendar, pest monitoring, saved-language guidance, dashboard entry, and Open-Meteo forecast integration are implemented in the local app. No farmer pilot or agronomist validation is claimed.

## Current implementation status

- **Farm Planner entry and screen:** Added to the signed-in dashboard with loading, retry, empty-crop, refresh, and responsive calendar states.
- **Crop calendar:** Added for Guava, Papaya, Brinjal, Castor, and Cumin, with English, Gujarati, or Hindi guidance chosen from the farmer profile. Seasonal timing is explicitly labeled as general where a district-specific source is not available.
- **Pest monitoring:** Added crop-specific visual signs and practical, non-chemical first steps. The interface links each topic to its cited ICAR reference and keeps this guidance separate from the model diagnosis.
- **Existing diagnosis:** The planner can open a recent diagnosis for the selected saved crop. This is shown as a prior result, not as a forecast-based risk prediction.
- **Weather:** A three-day Open-Meteo forecast now uses the saved village/city and district, with a state-qualified lookup when available. The authenticated API keeps a three-hour in-memory forecast cache and can show a clearly marked cached result for up to twelve hours if the provider is unavailable. It does not persist forecast coordinates or farmer locations. The app shows the matched forecast location, update time, provider attribution, privacy notice, localized forecast, and rule-based rain, heat, and wind planning notes.
- **Open-Meteo terms:** This implementation uses the free API and is suitable only for non-commercial use. It follows the provider's free-tier request limits and displays Open-Meteo/CC BY 4.0 attribution. Switch to a paid plan or another provider before commercial use.
- **Validation:** Focused provider tests and Dart analysis cover the implementation; the calendar and pest content still need review with a local agricultural expert and a farmer pilot.

When a weather provider is approved, the next increment should combine the selected crop and reported symptoms with recent local conditions to add useful context to disease recommendations. The forecast should remain a separate advisory signal and never turn into a confirmed diagnosis.

## What AgriAI already has

- Farmer profiles store country, state, district, village/city, crops cultivated, and preferred language.
- Farmers can update those fields in the profile screen.
- The Flutter app already has a dashboard and English, Gujarati, and Hindi localization.
- The backend already provides crop and diagnostic information for Guava, Papaya, Brinjal, Castor, and Cumin.

The current code does not yet provide a weather forecast service or a crop calendar.

## Proposed first release

### 1. Local weather and in-app alerts

- Derive a search location from the farmer's saved village/city, district, state, and country. Ask the farmer to correct it if the location cannot be matched confidently.
- Fetch a short local forecast through a backend service. Keep the provider behind a small service interface so it can be replaced later.
- Show the forecast location, forecast period, last updated time, and source attribution.
- Generate clear, rule-based alerts from forecast values, such as likely heavy rain, high wind, or high temperature. Explain the condition that caused each alert and use cautious wording.
- Cache forecast results per location for a short period and show the last available result if the weather provider is temporarily unavailable.
- Keep weather alerts in the app for the first release. Do not send weather messages to WhatsApp using the existing report/registration consent.

### 2. Crop calendar

- Add a month-by-month calendar for crops in the farmer's profile, initially covering Guava, Papaya, Brinjal, Castor, and Cumin.
- Show seasonal activities and crop stages in plain language, with the relevant month or growth stage.
- Tailor timing by the farmer's state or region only when a reliable regional source supports that timing. Otherwise label the calendar as general guidance.
- Let the farmer choose a crop and optionally enter a sowing or planting date to make stage timing more useful. A custom date should be stored only after confirming whether this needs to be part of the first release.
- Attach source and review information to each crop's calendar guidance so the entries can be checked and updated.

### 3. Pest and disease guidance

- Show crop-specific monitoring tips and early signs for pests and diseases already represented in AgriAI's supported crop/disease data.
- Prefer prevention, field observation, and non-chemical actions in the initial guidance.
- Connect a farmer's existing diagnosis to related crop guidance and relevant weather context, while keeping the model's diagnosis separate from any forecast-based risk hint.
- Do not provide pesticide product, dose, or spray instructions unless those details are reviewed against a current, authoritative crop advisory and are localized to the crop and region.
- Clearly state that a weather-based risk hint is not a confirmed pest or disease diagnosis.

### 4. Saved-language experience

- Use the language stored in the farmer profile for Farm Planner labels, weather alerts, calendar entries, and pest guidance.
- Keep the app's current language picker working; if a profile language is unavailable, fall back to the app's current language and then English.
- Review all first-release text in English, Gujarati, and Hindi. Do not translate agricultural chemical names or quantities automatically.

## Proposed user experience

1. The farmer opens the dashboard and sees a **Farm Planner** card with the saved location, a short weather summary, and the most relevant in-app alert.
2. The farmer opens the planner to view **Weather**, **Crop Calendar**, and **Pest Guidance** sections.
3. The farmer selects one of their saved crops to see the current seasonal activity and monitoring checklist.
4. The farmer can correct the displayed location or update crops and language in their profile.
5. If location, forecast, or crop information is unavailable, the app explains what is missing and offers a clear retry or profile update action.

## Proposed technical changes

### Backend

- Add a weather provider service that geocodes the saved text location and retrieves a forecast. Keep API calls on the backend rather than exposing a provider key or direct integration in the mobile app.
- Add an authenticated Farm Planner API response for the user's own profile. It should return location, forecast summary, alert reasons, selected crop guidance, source references, and timestamps.
- Keep weather alert rules deterministic and inspectable. Do not pass weather data into the trained diagnosis model in this release.
- Current in-app planning-note thresholds are 25 mm forecast precipitation (or at least 12 mm with at least 80% precipitation probability), 38 °C daily maximum temperature, and 40 km/h maximum wind speed. These are cautious product rules, not official severe-weather warnings or agronomic thresholds.
- Store curated calendar and pest guidance in version-controlled data files, with crop, region/season, language, source, and review date fields.
- Avoid a database migration for the initial version unless farmer-specific sowing dates or alert preferences are included.

### Frontend

- Add a Farm Planner entry and summary card to the dashboard.
- Add loading, empty, stale-data, provider-error, and successful forecast states.
- Add crop selection and calendar/pest guidance views using existing theme and localization patterns.
- Display forecast attribution and the forecast's last updated time.

### Data and provider choice

- Open-Meteo is the initial non-commercial forecast source. The free API has rate limits and requires CC BY 4.0 attribution. Before commercial deployment, select a provider with a suitable commercial license or purchase an Open-Meteo plan. See [Open-Meteo terms](https://open-meteo.com/en/terms), [forecast documentation](https://open-meteo.com/en/docs), and [geocoding documentation](https://open-meteo.com/en/docs/geocoding-api).
- Crop calendar and pest content must be based on current, region-appropriate agricultural extension sources, such as ICAR and the relevant state agricultural university. Weather data alone is not a source for pesticide recommendations.
- Include source links and a review date in the app or its guidance data so a teacher, agronomist, or farmer can verify where advice came from.

## Consent, privacy, and safety

- Use the address information already supplied by the farmer; do not request GPS permission for the initial version. The app tells farmers that their saved village/city and district are sent to Open-Meteo for forecast lookup.
- Use geocoded coordinates only to request the forecast; keep them in memory for the request and do not write them to the database.
- Keep each authenticated Farm Planner response scoped to the signed-in farmer.
- Weather alerts in the first release are in-app only. If WhatsApp weather notifications are added later, add a separate, explicit opt-in, message frequency controls, language-specific approved Meta templates, and an easy opt-out. Existing consent for registration confirmations or report PDFs is not consent for weather messages.
- Make uncertainty visible. A forecast or rule-based risk signal is advisory and must not be presented as a diagnosis or a guaranteed outcome.

## Delivery phases

### Phase 1: Curate and agree on content

- Confirm the target pilot region or districts.
- Collect and review crop calendars and pest guidance for the five supported crops.
- Confirm the project's use remains non-commercial while using Open-Meteo's free tier, or select another licensed provider.
- Review English, Gujarati, and Hindi wording with a domain reviewer where possible.

### Phase 2: Implement the first release

- Add backend geocoding/forecast retrieval, short-lived caching, and deterministic weather planning notes.
- Add the authenticated Farm Planner API and localized dashboard/planner screens.
- Add source-backed crop calendar and pest guidance for supported crops.
- Add clear fallback behavior when location or external weather data is unavailable.

### Phase 3: Validate with a small pilot

- Verify location matching and forecasts for representative districts and devices.
- Review the crop and pest guidance with an agricultural domain expert.
- Check all three languages, low-connectivity behavior, and alert wording with farmers.
- Record corrections before enabling wider use.

## First-release acceptance criteria

- A signed-in farmer sees a three-day forecast for a matched saved village/city or district, with source attribution and update time.
- The app presents planning notes only when a documented threshold is met and explains the forecast condition; these notes are not official warnings.
- A farmer can select a supported crop and see a source-backed calendar and pest checklist appropriate to their region when regional data is available.
- Dashboard and guidance text follow the farmer's saved language, with a predictable fallback.
- Missing location, unavailable weather, and unsupported crop cases have clear user-facing states.
- No weather WhatsApp message is sent without separate, explicit weather-alert consent.
- Weather context does not alter the existing ML diagnosis or claim a pest/disease is present.

## Demo narrative for a project review

“AgriAI uses the farmer's saved district, crops, and language to bring a local weather outlook, seasonal crop tasks, and crop-specific pest monitoring into one Farm Planner. Weather planning notes explain their trigger, crop guidance links to its sources, and the existing AI diagnosis remains distinct from the advisory. The initial weather integration uses Open-Meteo's free non-commercial API; proactive WhatsApp alerts would require separate opt-in.”
