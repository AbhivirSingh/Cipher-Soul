class DiaryModel {
  final String id;
  final DateTime createdAt;
  final String encryptedContent; // Mock encrypted content
  final bool isAudio;

  DiaryModel({
    required this.id,
    required this.createdAt,
    required this.encryptedContent,
    this.isAudio = false,
  });

  // Basic mock factory
  factory DiaryModel.mock(DateTime date) {
    return DiaryModel(
      id: date.millisecondsSinceEpoch.toString(),
      createdAt: date,
      encryptedContent: 'U2FsdGVkX1+MockEncryptedData==', // Placeholder
      isAudio: false,
    );
  }
}
