class Infographic {
  final String id;
  final String imagePath;
 

  Infographic({
    required this.id,
    required this.imagePath,

  });
}

class InfographicData {
  static List<Infographic> getInfographics() {
    return [
      Infographic(
        id: '1',
        imagePath: 'assets/images/banner1.jpeg',
        
      ),
      Infographic(
        id: '2',
        imagePath: 'assets/images/banner2.jpeg',
      ),
      Infographic(
        id: '3',
        imagePath: 'assets/images/banner3.jpeg',
        
      ),
    ];
  }
}