class PhoneInput {
  final String brand, os;
  final double screenCm, rearCam, frontCam, storage, ram, battery, weight, usageMonths;
  final int year;
  final bool has4g, has5g;
  final double? askingPrice;

  const PhoneInput({
    required this.brand, required this.os, required this.screenCm, required this.rearCam,
    required this.frontCam, required this.storage, required this.ram, required this.battery,
    required this.weight, required this.usageMonths, required this.year,
    this.has4g = true, this.has5g = false, this.askingPrice,
  });

  PhoneInput withAsking(double? a) => PhoneInput(
      brand: brand, os: os, screenCm: screenCm, rearCam: rearCam, frontCam: frontCam, storage: storage,
      ram: ram, battery: battery, weight: weight, usageMonths: usageMonths, year: year,
      has4g: has4g, has5g: has5g, askingPrice: a);

  Map<String, dynamic> toJson() => {
        'brand': brand, 'os': os, 'screen_size': screenCm, 'rear_camera_mp': rearCam,
        'front_camera_mp': frontCam, 'internal_memory': storage, 'ram': ram, 'battery': battery,
        'weight': weight, 'release_year': year, 'usage_months': usageMonths,
        'has_4g': has4g, 'has_5g': has5g,
        if (askingPrice != null) 'asking_price': askingPrice,
      };

  factory PhoneInput.fromJson(Map<String, dynamic> j) => PhoneInput(
        brand: j['brand'], os: j['os'], screenCm: (j['screen_size'] as num).toDouble(),
        rearCam: (j['rear_camera_mp'] as num).toDouble(), frontCam: (j['front_camera_mp'] as num).toDouble(),
        storage: (j['internal_memory'] as num).toDouble(), ram: (j['ram'] as num).toDouble(),
        battery: (j['battery'] as num).toDouble(), weight: (j['weight'] as num).toDouble(),
        usageMonths: (j['usage_months'] as num).toDouble(), year: (j['release_year'] as num).toInt(),
        has4g: j['has_4g'] ?? true, has5g: j['has_5g'] ?? false,
        askingPrice: (j['asking_price'] as num?)?.toDouble(),
      );
}
