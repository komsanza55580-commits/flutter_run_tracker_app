// ignore_for_file: sort_child_properties_last
 
import 'dart:typed_data';
 
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/run_supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
 
class UpdateDeleteRunUi extends StatefulWidget {
  final Run runData;
 
  const UpdateDeleteRunUi({super.key, required this.runData});
 
  @override
  State<UpdateDeleteRunUi> createState() => _UpdateDeleteRunUiState();
}
 
class _UpdateDeleteRunUiState extends State<UpdateDeleteRunUi> {
  // ตัวแปรเก็บรูปใหม่หากผู้ใช้เปลี่ยนรูป
  Uint8List? imageShow;
  XFile? imageUpload;
 
  // ตัวควบคุม TextField
  TextEditingController runWhereCtrl = TextEditingController();
  TextEditingController runPersonCtrl = TextEditingController();
  TextEditingController runDistanceCtrl = TextEditingController();
 
  // เปิดกล้องเพื่อถ่ายรูปใหม่
  Future<void> openCamera() async {
    final pickImage = await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickImage != null) {
      final byte = await pickImage.readAsBytes();
      setState(() {
        imageShow = byte;
        imageUpload = pickImage;
      });
    }
  }
 
  // เปิดแกลอรี่เพื่อเลือกรูปใหม่
  Future<void> openGallery() async {
    final pickImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickImage != null) {
      final byte = await pickImage.readAsBytes();
      setState(() {
        imageShow = byte;
        imageUpload = pickImage;
      });
    }
  }
 
  @override
  void initState() {
    super.initState();
    // นำข้อมูลเดิมมาแสดงในช่องกรอก
    runWhereCtrl.text = widget.runData.runWhere ?? '';
    runPersonCtrl.text = widget.runData.runPerson ?? '';
    runDistanceCtrl.text = widget.runData.runDistance?.toString() ?? '';
  }
 
  @override
  void dispose() {
    runWhereCtrl.dispose();
    runPersonCtrl.dispose();
    runDistanceCtrl.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // แสดง appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 6, 69),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
        ),
        title: const Text(
          'Run Tracker (แก้ไข/ลบ)',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      // ส่วนของ body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(55.0),
          child: Center(
            child: Column(
              children: [
                //---------------------------------------------------
                // หากข้อมูลไม่มีรูปให้แสดงรูป logo/หากมีรูปเดิมก็แสดงรูปเดิม/หากเลือกรูปใหม่ก็แสดงรูปใหม่
                imageShow != null
                    ? InkWell(
                        onTap: () {
                          openCamera();
                        },
                        child: Image.memory(
                          imageShow!,
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      )
                    : (widget.runData.runImageUrl != null &&
                            widget.runData.runImageUrl != '')
                        ? InkWell(
                            onTap: () {
                              openCamera();
                            },
                            child: Image.network(
                              widget.runData.runImageUrl!,
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          )
                        : InkWell(
                            onTap: () {
                              openCamera();
                            },
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                SizedBox(
                  height: 30,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิ่งที่ไหน',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runWhereCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น สวนสาธารณะ, ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิ่งกับใคร',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runPersonCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น เพื่อน, ครอบครัว, ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ระยะทาง',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runDistanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'เช่น 1, 5, ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                // ปุ่มบันทึกแก้ไขข้อมูล
                ElevatedButton(
                  onPressed: () async {
                    // ตรวจสอบว่ากรอกข้อมูลครบไหม
                    if (runWhereCtrl.text.isEmpty ||
                        runPersonCtrl.text.isEmpty ||
                        runDistanceCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
 
                    final distance = int.tryParse(runDistanceCtrl.text);
                    if (distance == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('กรุณากรอกระยะทางเป็นตัวเลขจำนวนเต็ม'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
 
                    // ตรวจสอบว่าได้ถ่ายหรือเลือกรูปไหม จะได้อัปโหลดรูปไปยัง supabase
                    // สร้างตัวแปรเก็บที่อยู่ไฟล์ที่ได้หากมีการอัปโหลด (ถ้าไม่ได้เปลี่ยนรูปใช้รูปเดิม)
                    String imageUrl = widget.runData.runImageUrl ?? '';
                    if (imageShow != null && imageUpload != null) {
                      // ตรวจสอบว่ามีรูปเดิมไหม จะได้ลบทิ้งก่อนที่จะอัปโหลดรูปใหม่
                      if (widget.runData.runImageUrl != null &&
                          widget.runData.runImageUrl != '') {
                        // ตัด imageUrl ให้เหลือแต่ชื่อไฟล์เท่านั้น
                        String fileName =
                            widget.runData.runImageUrl!.split('/').last;
 
                        await RunSupabaseService().removeFile(fileName);
                      }
 
                      // ทำการอัปโหลดรูปไปยัง supabase
                      imageUrl =
                          await RunSupabaseService().uploadFile(imageUpload!);
                    }
 
                    // บันทึกแก้ไขข้อมูลที่ป้อนลงตารางในฐานข้อมูล
                    // 1. แพ็กข้อมูลก่อนส่งไปบันทึก
                    Run updatedRun = Run(
                      runWhere: runWhereCtrl.text,
                      runPerson: runPersonCtrl.text,
                      runDistance: distance,
                      runImageUrl: imageUrl,
                    );
                    // 2. ส่งข้อมูลไปบันทึก
                    await RunSupabaseService().updateRun(updatedRun, widget.runData.id!);
 
                    if (!context.mounted) return;
                    // 3. แสดงข้อความแจ้งเตือนว่าบันทึกสำเร็จแล้ว
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('บันทึกแก้ไขข้อมูลสำเร็จ'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    // 4. ย้อนกลับไปหน้าก่อนหน้าที่เปิดมา
                    Navigator.pop(context);
                  },
                  child: Text(
                    'บันทึกแก้ไขข้อมูล',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 6, 156, 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    fixedSize: Size(
                      MediaQuery.of(context).size.width * 0.8,
                      50,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                // ปุ่มลบข้อมูล
                ElevatedButton(
                  onPressed: () async {
                    // ลบไฟล์รูปออกจาก bucket แต่อย่าลืมตรวจสอบก่อนว่าข้อมูลนั้นมีรูปหรือเปล่า
                    if (widget.runData.runImageUrl != null &&
                        widget.runData.runImageUrl != '') {
                      // ตัด imageUrl ให้เหลือแต่ชื่อไฟล์เท่านั้น
                      String fileName =
                          widget.runData.runImageUrl!.split('/').last;
 
                      await RunSupabaseService().removeFile(fileName);
                    }
 
                    // ลบข้อมูลออกจาก table
                    await RunSupabaseService().deleteRun(widget.runData.id!);
 
                    if (!context.mounted) return;
                    // แจ้งผล
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('ลบข้อมูลเรียบร้อย'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  child: Text(
                    'ลบข้อมูล',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 234, 0, 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    fixedSize: Size(
                      MediaQuery.of(context).size.width * 0.8,
                      50,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
 