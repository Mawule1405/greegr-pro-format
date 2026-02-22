class Client {
  final String id;
  final String name;
  final String phoneNumber;

  Client({
    required this.id,
    required this.name,
    required this.phoneNumber,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 
    'name': name, 
    'phoneNumber': phoneNumber
  };

  factory Client.fromMap(Map<String, dynamic> map) => Client(
    id: map['id'],
    name: map['name'],
    phoneNumber: map['phoneNumber'],
  );

}