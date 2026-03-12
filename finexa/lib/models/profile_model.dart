import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  String id;
  String name;
  String email;
  String? photoUrl;
  String about; // << NEW
  double monthlyBudget;
  double spentThisMonth;
  DateTime createdAt;
  DateTime updatedAt;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.about, // << NEW
    required this.monthlyBudget,
    required this.spentThisMonth,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProfileModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      about: data['about'] ?? '', // << NEW
      monthlyBudget: (data['monthlyBudget'] ?? 0).toDouble(),
      spentThisMonth: (data['spentThisMonth'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'about': about, // << NEW
      'monthlyBudget': monthlyBudget,
      'spentThisMonth': spentThisMonth,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? about, // << NEW
    double? monthlyBudget,
    double? spentThisMonth,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      about: about ?? this.about, // << NEW
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      spentThisMonth: spentThisMonth ?? this.spentThisMonth,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
