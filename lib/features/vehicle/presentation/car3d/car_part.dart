/// Bagian mobil yang bisa dipilih dan didekati kamera.
enum CarPart {
  lights('Lampu'),
  cabin('Kabin'),
  tires('Ban'),
  hood('Kap'),
  doors('Kunci'),
  power('Daya');

  const CarPart(this.label);

  final String label;
}
