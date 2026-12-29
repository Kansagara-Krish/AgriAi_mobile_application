import 'app_localizations.dart';

String localizedCrop(String crop, AppLocalizations l10n) {
  final normalized = crop.trim().toLowerCase();
  final translated = switch (normalized) {
    'guava' => l10n.cropGuava,
    'papaya' => l10n.cropPapaya,
    'brinjal' || 'eggplant' => l10n.cropBrinjal,
    'castor' => l10n.cropCastor,
    'cumin' => l10n.cropCumin,
    _ => crop,
  };
  return translated.split(' (').first;
}

String localizedRisk(String risk, AppLocalizations l10n) {
  return switch (risk.trim().toLowerCase()) {
    'low' => l10n.displayRiskLow,
    'moderate' || 'medium' => l10n.displayRiskModerate,
    'high' => l10n.displayRiskHigh,
    'severe' || 'critical' => l10n.displayRiskSevere,
    _ => risk.trim().isEmpty ? l10n.commonUnknown : risk,
  };
}

String localizedSoilStatus(String status, AppLocalizations l10n) {
  return switch (status.trim().toLowerCase()) {
    'healthy' => l10n.soilStatusHealthy,
    'unhealthy' || 'poor' => l10n.soilStatusUnhealthy,
    'inconclusive' => l10n.soilStatusInconclusive,
    _ => status,
  };
}

String localizedSoilFeature(String feature, AppLocalizations l10n) {
  return switch (feature.trim().toLowerCase()) {
    'ph' => l10n.soilPh,
    'conductivity' || 'ec' => l10n.soilConductivity,
    'nitrogen' => l10n.soilNitrogen,
    'phosphorus' => l10n.soilPhosphorus,
    'potassium' => l10n.soilPotassium,
    'copper' => l10n.soilCopper,
    'ferrous' || 'iron' => l10n.soilFerrous,
    'manganese' => l10n.soilManganese,
    'sulphur' || 'sulfur' => l10n.soilSulphur,
    'zinc' => l10n.soilZinc,
    'lai' => l10n.soilLai,
    'tii' => l10n.soilTii,
    'ari' => l10n.soilAri,
    'rbi' => l10n.soilRbi,
    'cri' => l10n.soilCri,
    'fai' => l10n.soilFai,
    'mri' => l10n.soilMri,
    'hci' => l10n.soilHci,
    'c/n_ratio' => l10n.soilCnRatio,
    _ => feature,
  };
}

String localizedDirection(String direction, AppLocalizations l10n) {
  return switch (direction.trim().toLowerCase()) {
    'positive' || 'increases' || 'increased' => l10n.displayPositiveImpact,
    'negative' || 'decreases' || 'decreased' => l10n.displayNegativeImpact,
    _ => direction,
  };
}

String localizedPrescriptionCategory(String category, AppLocalizations l10n) {
  final normalized = category.trim().toLowerCase().replaceAll('_', ' ');
  if (normalized == 'soil amendment') return l10n.displaySoilAmendment;
  if (normalized == 'no chemical fertilizer') return l10n.displayNoChemical;
  if (normalized.endsWith(' supplement')) {
    final feature = normalized.substring(
      0,
      normalized.length - ' supplement'.length,
    );
    return '${localizedSoilFeature(feature, l10n)} ${l10n.displaySupplement}';
  }
  return category;
}

String localizedAgronomyText(String value, AppLocalizations l10n) {
  final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  final translation = switch (normalized) {
    'validated broad-spectrum bio-fungicide / copper oxychloride' =>
      l10n.displayProtectionBroadSpectrumCopper,
    'validated bio-fungicide / copper oxychloride' =>
      l10n.displayProtectionBiofungicideCopper,
    'isolate infected foliage and spray in early morning or late evening.' =>
      l10n.displayProtectionIsolateAndSpray,
    'agricultural gypsum / organic bio-compost' =>
      l10n.prescriptionGypsumCompost,
    'agricultural gypsum / acidifying organic compost' =>
      l10n.prescriptionGypsumAcidifyingCompost,
    'counterbalance soil ionic imbalances before planting.' =>
      l10n.prescriptionCounterbalanceIons,
    'leach excessive soluble salts before applying mineral fertilizers.' =>
      l10n.prescriptionLeachSalts,
    'sensor indices indicate sub-optimal soil condition.' =>
      l10n.prescriptionSuboptimalSoil,
    'salinity osmotic barrier prevents root absorption.' =>
      l10n.prescriptionSalinityBarrier,
    'no fertilizer' => l10n.prescriptionNoFertilizer,
    'cease fertilizer application & irrigate' ||
    'cease fertilizer application and irrigate' =>
      l10n.prescriptionStopFertilizerIrrigate,
    _ => null,
  };
  if (translation != null) return translation;

  final protectionDosage = RegExp(
    r'^([\d,.]+)\s*gm\s*/\s*l\s*water(?:\s+(foliar spray))?$',
  ).firstMatch(normalized);
  if (protectionDosage != null) {
    final amount = protectionDosage.group(1)!;
    return protectionDosage.group(2) == null
        ? l10n.displayProtectionDosagePerLiter(amount)
        : l10n.displayProtectionDosageFoliar(amount);
  }

  final dosage = RegExp(r'^([\d,.]+(?:\s*-\s*[\d,.]+)?)\s*kg/ha broadcast(.*)$')
      .firstMatch(normalized);
  if (dosage != null) {
    final amount = dosage.group(1)!.replaceAll(RegExp(r'\s+'), ' ');
    final method = dosage.group(2)!.trim();
    if (method == 'incorporation') {
      return l10n.prescriptionBroadcastIncorporation(amount);
    }
    if (method == 'with heavy irrigation flushing') {
      return l10n.prescriptionBroadcastFlush(amount);
    }
  }
  return value.replaceAll(
    RegExp(r'copper\s+oxychloride', caseSensitive: false),
    l10n.displayCopperOxychloride,
  );
}

String localizedUrgency(String urgency, AppLocalizations l10n) {
  return switch (urgency.trim().toLowerCase()) {
    'immediate application' => l10n.displayImmediateApplication,
    'standard' => l10n.displayStandardUrgency,
    'high' => localizedRisk(urgency, l10n),
    _ => urgency,
  };
}

String localizedErrorDetails(String details, AppLocalizations l10n) {
  final normalized = details.toLowerCase();
  if (normalized.contains('socketexception') ||
      normalized.contains('failed host lookup') ||
      normalized.contains('connection refused') ||
      normalized.contains('timeoutexception') ||
      normalized.contains('timed out') ||
      normalized.contains('timeout') ||
      normalized.contains('xmlhttprequest') ||
      normalized.contains('clientexception')) {
    return l10n.authNetworkError;
  }
  if (normalized.contains('401') ||
      normalized.contains('unauthorized') ||
      normalized.contains('invalid credentials')) {
    return l10n.authInvalidCredentials;
  }
  if (normalized.contains('failed to fetch model status') ||
      normalized.contains('failed to fetch record')) {
    return l10n.authSomethingWrong;
  }
  return details;
}

String localizedIntegratedWarning(String warning, AppLocalizations l10n) {
  final mismatch = RegExp(
    r"Selected crop is '([^']+)', but leaf image is diagnosed as '([^']+)'",
    caseSensitive: false,
  ).firstMatch(warning);
  if (mismatch != null) {
    return l10n.integratedWarningCropMismatch(
      localizedCrop(mismatch.group(1)!, l10n),
      localizedDiagnosis(mismatch.group(2)!, l10n),
    );
  }
  final confidence = RegExp(
    r'LOW VISION CONFIDENCE \(([\d.]+)%',
    caseSensitive: false,
  ).firstMatch(warning);
  if (confidence != null) {
    return l10n.integratedWarningLowConfidence(confidence.group(1)!);
  }
  if (warning.toLowerCase().contains('unverified sample pairing')) {
    return l10n.integratedWarningUnpaired;
  }
  final salinity = RegExp(
    r'Soil EC is ([\d.]+) µS/cm and pH is ([\d.]+)',
    caseSensitive: false,
  ).firstMatch(warning);
  if (salinity != null) {
    return l10n.integratedWarningSalinity(
      salinity.group(1)!,
      salinity.group(2)!,
    );
  }
  final soilModelLimit = RegExp(
    r"SOIL MODEL LIMITATION:\s*(.+?)\s+fall outside the model's training range",
    caseSensitive: false,
  ).firstMatch(warning);
  if (soilModelLimit != null) {
    final rawFeatures = soilModelLimit.group(1)!.trim();
    final features =
        rawFeatures.toLowerCase().contains('one or more measurements')
        ? switch (l10n.localeName.split('_').first) {
            'hi' => 'मिट्टी के कुछ माप',
            'gu' => 'જમીનનાં કેટલાક માપ',
            _ => 'some soil readings',
          }
        : rawFeatures
              .split(',')
              .map((feature) => localizedSoilFeature(feature.trim(), l10n))
              .join(', ');
    return l10n.integratedWarningSoilModelLimit(features);
  }
  return warning;
}

String localizedIntegratedSummary(String summary, AppLocalizations l10n) {
  final optimal = RegExp(
    r'OPTIMAL & HEALTHY:\s*(\w+)',
    caseSensitive: false,
  ).firstMatch(summary);
  if (optimal != null) {
    return l10n.integratedSummaryOptimal(
      localizedCrop(optimal.group(1)!, l10n),
    );
  }
  final biotic = RegExp(
    r"Foliar pathogen identified as '([^']+)'",
    caseSensitive: false,
  ).firstMatch(summary);
  if (biotic != null) {
    return l10n.integratedSummaryBiotic(
      localizedDiagnosis(biotic.group(1)!, l10n),
    );
  }
  final soilDeficit = RegExp(
    r'SOIL DEFICIENCIES IDENTIFIED:\s*Crop\s+([^.]+)',
    caseSensitive: false,
  ).firstMatch(summary);
  if (soilDeficit != null) {
    return l10n.integratedSummarySoilDeficit(
      localizedCrop(soilDeficit.group(1)!.trim(), l10n),
    );
  }
  final completed = RegExp(
    r'MULTIMODAL DIAGNOSIS COMPLETED for ([^.]+)',
    caseSensitive: false,
  ).firstMatch(summary);
  if (completed != null) {
    return l10n.integratedSummaryCompleted(
      localizedCrop(completed.group(1)!.trim(), l10n),
    );
  }
  return summary;
}

String localizedDiagnosis(String value, AppLocalizations l10n) {
  final normalized = value
      .trim()
      .replaceAll('_', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .toLowerCase();
  final crop = const [
    'brinjal',
    'castor',
    'cumin',
    'guava',
    'papaya',
  ].firstWhere((name) => normalized.startsWith('$name '), orElse: () => '');
  final condition = crop.isEmpty
      ? normalized
      : normalized.substring(crop.length).trim();
  if (l10n.localeName.startsWith('en')) {
    final readable = switch (condition) {
      'healthy' => 'Healthy',
      'early leaf spot' => 'Early leaf spot',
      'eggplant wilt disease' || 'wilt' => 'Fusarium / bacterial wilt',
      'leaf curl' || 'leaf curl viral diseases' => 'Leaf curl virus',
      'little leaf' => 'Little leaf',
      'magnessium' || 'magnesium' || 'magnesiuam' => 'Magnesium deficiency',
      'mosaic' => 'Mosaic / ringspot virus',
      'nitrogen' => 'Nitrogen deficiency',
      'pest damage' || 'peast disease' => 'Pest damage',
      'pottasium' || 'pottassium' => 'Potassium deficiency',
      'alternia leaf blight' || 'alternatia blight' => 'Alternaria blight',
      'bacterial leaf blight' => 'Bacterial leaf spot',
      'cercospera leaf spot' => 'Cercospora leaf spot',
      'insect infection' => 'Insect damage',
      'powdery mildew' => 'Powdery mildew',
      'algal leaf spot' => 'Algal leaf spot',
      'anthrecnose' => 'Anthracnose',
      'anthracnose cercospora' ||
      'anthracnose / cercospora' => 'Anthracnose / Cercospora leaf spot',
      'fungal infection' => 'Fungal infection',
      'phosphorus' => 'Phosphorus deficiency',
      'bacterial leaf spot' => 'Bacterial leaf spot',
      'blackspot' => 'Black spot',
      'rust fungal' || 'rust' => 'Fungal rust',
      _ => null,
    };
    if (readable == null) return value.trim();
    if (crop.isEmpty) return readable;
    final cropName = crop[0].toUpperCase() + crop.substring(1);
    return '$cropName $readable';
  }
  final translatedCondition = switch (condition) {
    'healthy' => l10n.displayDiseaseHealthy,
    'early leaf spot' => l10n.displayDiseaseEarlyLeafSpot,
    'eggplant wilt disease' || 'wilt' => l10n.displayDiseaseWilt,
    'leaf curl' || 'leaf curl viral diseases' => l10n.displayDiseaseLeafCurl,
    'little leaf' => l10n.displayDiseaseLittleLeaf,
    'magnessium' ||
    'magnesium' ||
    'magnesium deficiency' ||
    'magnesiuam' => l10n.displayDiseaseMagnesiumDeficiency,
    'mosaic' => l10n.displayDiseaseMosaic,
    'nitrogen' ||
    'nitrogen deficiency' => l10n.displayDiseaseNitrogenDeficiency,
    'pest damage' => l10n.displayDiseasePestDamage,
    'pottasium' ||
    'pottassium' ||
    'potassium' ||
    'potassium deficiency' => l10n.displayDiseasePotassiumDeficiency,
    'alternia leaf blight' ||
    'alternatia blight' ||
    'alternaria blight' => l10n.displayDiseaseAlternariaBlight,
    'bacterial leaf blight' => l10n.displayDiseaseBacterialBlight,
    'cercospera leaf spot' ||
    'cercospora leaf spot' => l10n.displayDiseaseCercosporaSpot,
    'insect infection' => l10n.displayDiseaseInsectInfection,
    'peast disease' => l10n.displayDiseasePestDamage,
    'powdery mildew' => l10n.displayDiseasePowderyMildew,
    'algal leaf spot' => l10n.displayDiseaseAlgalSpot,
    'anthrecnose' || 'anthracnose' => l10n.displayDiseaseAnthracnose,
    'anthracnose cercospora' ||
    'anthracnose / cercospora' => l10n.displayDiseaseAnthracnoseCercospora,
    'fungal infection' => l10n.displayDiseaseFungalInfection,
    'phosphorus' ||
    'phosphorus deficiency' => l10n.displayDiseasePhosphorusDeficiency,
    'bacterial leaf spot' => l10n.displayDiseaseBacterialSpot,
    'blackspot' => l10n.displayDiseaseBlackSpot,
    'rust fungal' || 'rust' => l10n.displayDiseaseRust,
    _ => value.trim().replaceAll('_', ' '),
  };

  if (crop.isEmpty) return translatedCondition;
  return '${localizedCrop(crop, l10n)} $translatedCondition';
}
