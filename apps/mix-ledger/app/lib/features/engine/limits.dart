/// Every limit and range in spec.md ("Limits & performance", "Rules"), plus
/// the ranges the spec leaves open (marked "builder").
class Limits {
  static const int maxBatches = 200;
  static const int maxRunsPerBatch = 500;
  static const int maxLabel = 40;
  static const int maxNote = 200;

  static const int minBaseSec = 10; // 0:10
  static const int maxBaseSec = 3600; // 60:00
  static const int minXTenths = 0; // 0 %
  static const int maxXTenths = 500; // 50 %
  static const int minY = 0;
  static const int maxY = 600;
  static const int minN = 0;
  static const int maxN = 100;
  static const int minZ = 1;
  static const int maxZ = 500;
  static const int minEqCenti = 5; // 0.05
  static const int maxEqCenti = 500; // 5

  // builder: ranges the spec does not give.
  static const int minVolume = 1;
  static const int maxVolume = 20000;
  static const int minCapacityCenti = 10; // 0.1 roll
  static const int maxCapacityCenti = 100000; // 1000 rolls
  static const int minShelfDays = 1;
  static const int maxShelfDays = 3650;
  static const int maxClipTestsPerBatch = 500;
  static const int minClipTenths = 1; // 0.1 s
  static const int maxClipTenths = 6000; // 600 s
  static const int maxPiecesPerFormat = 99;
  static const int maxCustomFormats = 10;
  static const int maxFormatLabel = 20;
  static const int maxDilutionTenths = 10000; // 1 + 1000
  static const int maxTankTenths = 200000; // 20,000 ml
}
