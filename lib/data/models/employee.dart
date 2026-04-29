class Employee {
  final int? id;
  final String name;
  final String position;
  final String department;
  final String email;
  final String? photoUrl;

  Employee({
    this.id,
    required this.name,
    required this.position,
    required this.department,
    required this.email,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'position': position,
    'department': department,
    'email': email,
    'photoUrl': photoUrl,
  };

  factory Employee.fromMap(Map<String, dynamic> map) => Employee(
    id: map['id'],
    name: map['name'],
    position: map['position'],
    department: map['department'],
    email: map['email'],
    photoUrl: map['photoUrl'],
  );
}