import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'intern' or 'supervisor'
  final String? school;
  final String? course;
  final String? year;
  final int ojtHours;
  final String? photoUrl;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.school,
    this.course,
    this.year,
    this.ojtHours = 0,
    this.photoUrl,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'intern',
      school: data['school'],
      course: data['course'],
      year: data['year'],
      ojtHours: data['ojtHours'] ?? 0,
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'school': school,
      'course': course,
      'year': year,
      'ojtHours': ojtHours,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assignedBy;
  final String assignedByName;
  final String assignedTo;
  final String assignedToName;
  final DateTime deadline;
  final String status; // 'pending', 'in_progress', 'completed'
  final DateTime createdAt;
  final DateTime? completedAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedBy,
    required this.assignedByName,
    required this.assignedTo,
    required this.assignedToName,
    required this.deadline,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return TaskModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      assignedBy: data['assignedBy'] ?? '',
      assignedByName: data['assignedByName'] ?? '',
      assignedTo: data['assignedTo'] ?? '',
      assignedToName: data['assignedToName'] ?? '',
      deadline: (data['deadline'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'assignedBy': assignedBy,
      'assignedByName': assignedByName,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'deadline': Timestamp.fromDate(deadline),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }
}

class StaffModel {
  final String id;
  final String name;
  final String position;
  final String department;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String? bio;

  StaffModel({
    required this.id,
    required this.name,
    required this.position,
    required this.department,
    required this.email,
    this.phone,
    this.photoUrl,
    this.bio,
  });

  factory StaffModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return StaffModel(
      id: doc.id,
      name: data['name'] ?? '',
      position: data['position'] ?? '',
      department: data['department'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      photoUrl: data['photoUrl'],
      bio: data['bio'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'position': position,
      'department': department,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'bio': bio,
    };
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      receiverId: data['receiverId'] ?? '',
      receiverName: data['receiverName'] ?? '',
      message: data['message'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
    };
  }
}

class CompanyInfo {
  final String vision;
  final String mission;
  final String values;
  final String background;
  final List<String> policies;

  CompanyInfo({
    required this.vision,
    required this.mission,
    required this.values,
    required this.background,
    required this.policies,
  });

  factory CompanyInfo.fromMap(Map<String, dynamic> data) {
    return CompanyInfo(
      vision: data['vision'] ?? '',
      mission: data['mission'] ?? '',
      values: data['values'] ?? '',
      background: data['background'] ?? '',
      policies: List<String>.from(data['policies'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vision': vision,
      'mission': mission,
      'values': values,
      'background': background,
      'policies': policies,
    };
  }
}
