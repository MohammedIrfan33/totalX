import 'dart:io';

import 'package:flutter/material.dart';
import 'package:totalx/core/constants/app_constants.dart';

enum AgeFilter {
  all('All'),
  elder('Age: Elder (60+)'),
  younger('Age: Younger (< 60)');

  const AgeFilter(this.label);

  final String label;

  bool matches(int age) => switch (this) {
        AgeFilter.all => true,
        AgeFilter.elder => age >= AppConstants.elderAgeThreshold,
        AgeFilter.younger => age < AppConstants.elderAgeThreshold,
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.age,
    this.phone = '',
    this.photo,
    this.photoPath,
  });

  final String id;
  final String name;
  final int age;
  final String phone;
  final ImageProvider? photo;
  final String? photoPath;

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final path = map['photo_path'] as String?;
    return AppUser(
      id: map['id'].toString(),
      name: map['name'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      phone: map['phone'] as String? ?? '',
      photoPath: path,
      photo: path != null && path.isNotEmpty ? FileImage(File(path)) : null,
    );
  }

  Map<String, dynamic> toMap({int? createdAt}) {
    final resolvedPath = photoPath ??
        (photo is FileImage ? (photo! as FileImage).file.path : null);
    return {
      'id': id,
      'name': name,
      'age': age,
      'phone': phone,
      'photo_path': resolvedPath,
      'created_at': createdAt ?? DateTime.now().microsecondsSinceEpoch,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    int? age,
    String? phone,
    ImageProvider? photo,
    String? photoPath,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      photo: photo ?? this.photo,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
