// ignore_for_file: sort_child_properties_last

import 'dart:typed_data';

import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/run_supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class AddRunUi extends StatefulWidget {
  const AddRunUi({super.key});

  @override
  State<AddRunUi> createState() => _AddRunUiState();
}

class _AddRunUiState extends State<AddRunUi> {
  // รูปที่เลือก (ไว้แสดง และไว้อัปโหลด)
  Uint8List? imageShow;
  XFile? imageUpload;

  // กันการกดบันทึกซ้ำ
  bool isSaving = false;

  // ตัวควบคุม TextField
  final runWhereCtrl = TextEditingController();
  final runPersonCtrl = TextEditingController();
  final runDistanceCtrl = TextEditingController();

  @override
  void dispose() {
    runWhereCtrl.dispose();
    runPersonCtrl.dispose();
    runDistanceCtrl.dispose();
    super.dispose();
  }

  // เปิดกล้อง
  Future<void> openCamera() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      imageShow = bytes;
      imageUpload = picked;
    });
  }

  // แสดงข้อความแจ้งเตือน
  void showMessage(String text, Color color, [int seconds = 2]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        duration: Duration(seconds: seconds),
      ),
    );
  }

  // บันทึกข้อมูล
  Future<void> saveRun() async {
    final where = runWhereCtrl.text.trim();
    final person = runPersonCtrl.text.trim();
    final distance = int.tryParse(runDistanceCtrl.text.trim());

    if (where.isEmpty || person.isEmpty || distance == null) {
      showMessage('กรอกให้ครบ และระยะทางเป็นตัวเลขจำนวนเต็ม', Colors.red);
      return;
    }

    setState(() => isSaving = true);

    try {
      // อัปโหลดรูป (ถ้ามี)
      String imageUrl = '';
      if (imageUpload != null) {
        imageUrl = await RunSupabaseService().uploadFile(imageUpload!);
      }

      // บันทึกลงตาราง
      await RunSupabaseService().addRun(
        Run(
          runWhere: where,
          runPerson: person,
          runDistance: distance,
          runImageUrl: imageUrl,
        ),
      );

      if (!mounted) return;
      showMessage('บันทึกข้อมูลสำเร็จ', Colors.green);
      Navigator.pop(context);
    } catch (e) {
      debugPrint('บันทึกไม่สำเร็จ: $e');
      if (!mounted) return;
      setState(() => isSaving = false);
      showMessage('บันทึกไม่สำเร็จ: $e', Colors.red, 15);
    }
  }

  // ช่องกรอกพร้อมหัวข้อ
  Widget inputField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
              contentPadding: const EdgeInsets.all(10.0),
            ),
          ),
        ],
      ),
    );
  }

  // รูปแบบปุ่ม
  ButtonStyle buttonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4.0),
      ),
      fixedSize: Size(MediaQuery.of(context).size.width * 0.8, 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageSize = MediaQuery.of(context).size.width * 0.5;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 6, 69),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        title: const Text(
          'Run Tracker (เพิ่ม)',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(55.0),
        child: Column(
          children: [
            InkWell(
              onTap: openCamera,
              child: imageShow == null
                  ? Icon(
                      Icons.camera_alt,
                      size: imageSize,
                      color: const Color.fromARGB(255, 170, 169, 170),
                    )
                  : Image.memory(
                      imageShow!,
                      width: imageSize,
                      height: imageSize,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(height: 30),
            inputField('วิ่งที่ไหน', 'เช่น สวนสาธารณะ, ....', runWhereCtrl),
            inputField('วิ่งกับใคร', 'เช่น เพื่อน, ครอบครัว, ....', runPersonCtrl),
            inputField(
              'ระยะทาง',
              'เช่น 1, 5, ....',
              runDistanceCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: isSaving ? null : saveRun,
              child: Text(
                isSaving ? 'กำลังบันทึก...' : 'บันทึก',
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
              style: buttonStyle(const Color.fromARGB(255, 6, 156, 11)),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'ยกเลิก',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              style: buttonStyle(const Color.fromARGB(255, 234, 0, 0)),
            ),
          ],
        ),
      ),
    );
  }
}