//ไฟล์ประเภท service เป็นไฟล์ที่มีคำสั่งที่ทำงานกับตารางฐานข้อมูล
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
 
class RunSupabaseService {
  //สร้าง object ของ SupabaseService เพื่อเรียกใช้งานคำสั่งต่างๆ ของ SupabaseService
  final SupabaseClient supabase = Supabase.instance.client;
 
  Future<List<Run>> getAllRuns() async {
    final responseData = await supabase.from('run_tb').select('*');

    return responseData.map((e) => Run.fromJson(e)).toList();
  }

  //คำสั่ง update ไฟล์ไปยัง Bucket: run_bk ของ Supabase Storage
  Future<String> uploadFile(XFile fileUpload) async {
    //ตั้งชื่อไฟล์มฃใหม่โดยใช้เวลาเป็นชื่อไฟล์ เพื่อป้องกันการซ้ำกันของชื่อไฟล์
    final newFileName =
        '${DateTime.now().millisecondsSinceEpoch}_${fileUpload.name}';
 
    //upload ไฟล์ไปยัง Bucket: run_bk ด้วยชื่อไฟล์ใหม่
    await supabase.storage.from('run_bk').uploadBinary(
          newFileName,
          await fileUpload.readAsBytes(),
          fileOptions: FileOptions(contentType: fileUpload.mimeType),
        );
 
    //เอาที่อยู่ของไฟล์ส่งกลับไปที่จุด upload เพื่อเอาไปเก็บในตาราง run_tb ของ Supabase Database
    return supabase.storage.from('run_bk').getPublicUrl(newFileName);
  }
 
  //คำสั่งเพิ่มข้อมูลในตาราง run_tb
  Future<void> addRun(Run runData) async {
    await supabase.from('run_tb').insert({
      'runWhere': runData.runWhere,
      'runPerson': runData.runPerson,
      'runDistance': runData.runDistance,
      'runImageUrl': runData.runImageUrl,
    });
  }
 
  // คำสั่งแก้ไขข้อมูลในตาราง run_tb -------------------------------------------
  Future<void> updateRun(Run runData, String id) async {
    await supabase.from('run_tb').update({
      'runWhere': runData.runWhere,
      'runPerson': runData.runPerson,
      'runDistance': runData.runDistance,
      'runImageUrl': runData.runImageUrl,
    }).eq('id', id);
  }
 
  // คำสั่งลบข้อมูลในตาราง run_tb ----------------------------------------------
  Future<void> deleteRun(String id) async {
    await supabase.from('run_tb').delete().eq('id', id);
  }
 
  // คำสั่ง Remove ไฟล์ออกจาก Bucket: run_bk ที่ Storage ของ Supabase ----------
  Future<void> removeFile(String fileRemove) async {
    await supabase.storage.from('run_bk').remove([fileRemove]);
  }
}
 
 