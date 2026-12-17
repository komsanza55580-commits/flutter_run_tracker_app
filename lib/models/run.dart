class Run {
  //ตัวแปรที่แมพกับคอลัมน์ในตาราง
  String? id;
  String? createdAt;
  String? runWhere;
  String? runPerson;
  int? runDistance;
  String? runImageUrl;
 
  //constructor เพื่อสร้าง object เเละแพ็คข้อมูล
  Run({
    this.id,
    this.createdAt,
    this.runWhere,
    this.runPerson,
    this.runDistance,
    this.runImageUrl,
  });
 
  //คำสั่งเพื่อเเปลงข้อมูลจาก json เป็น opject
  factory Run.fromJson(Map<String, dynamic> json) {
    return Run(
      id: json['id'],
      createdAt: json['created_at'],
      runWhere: json['runWhere'],
      runPerson: json['runPerson'],
      runDistance: json['runDistance'] as int?,
      runImageUrl: json['runImageUrl'] ?? '',
    );
  }
 
  //คำสั่งเพื่อเเปลงข้อมูลจาก object เป็น json
  Map<String, dynamic> toJson() {
    return {      
      'runWhere': runWhere,
      'runPerson': runPerson,
      'runDistance': runDistance,
      'runImageUrl': runImageUrl,
    };
  }
}
 
 