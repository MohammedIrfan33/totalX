import 'dart:io';

import 'package:flutter/material.dart';

enum AgeFilter {
  all('All'),
  below25('Age: Below 25'),
  above25('Age: Above 25');

  const AgeFilter(this.label);

  final String label;

  bool matches(int age) => switch (this) {
        AgeFilter.all => true,
        AgeFilter.below25 => age < 25,
        AgeFilter.above25 => age > 25,
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.age,
    this.photo,
    this.photoPath,
  });

  final String id;
  final String name;
  final int age;
  final ImageProvider? photo;
  final String? photoPath;

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final path = map['photo_path'] as String?;
    return AppUser(
      id: map['id'].toString(),
      name: map['name'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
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
      'photo_path': resolvedPath,
      'created_at': createdAt ?? DateTime.now().microsecondsSinceEpoch,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    int? age,
    ImageProvider? photo,
    String? photoPath,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      photo: photo ?? this.photo,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
