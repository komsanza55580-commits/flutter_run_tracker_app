import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/run_supabase_service.dart';
import 'package:flutter_run_tracker_app/views/add_run_ui.dart';
import 'package:flutter_run_tracker_app/views/update_delete_run_ui.dart';
import 'package:material_ui/material_ui.dart';

class ShowAllRunUi extends StatefulWidget {
  const ShowAllRunUi({super.key});
 
  @override
  State<ShowAllRunUi> createState() => _ShowAllRunUiState();
}
 
class _ShowAllRunUiState extends State<ShowAllRunUi> {
  // สร้างตัวแปรเก็บข้อมูลที่ดึงมาจาก run_tb ที่ supabase
  List<Run>? runDatas;
 
  // สร้างเมธอดเพื่อเรียกใช้คำสั่งดึงข้อมูลจาก supabase มาเก็บในตัวแปร runDatas ที่สร้างไว้
  Future<void> getAllRunDatas() async {
    final datas = await RunSupabaseService().getAllRuns();
 
    setState(() {
      runDatas = datas;
    });
  }
 
  @override
  void initState() {
    // เรียกใช้เมธอดเพื่อดึงข้อมูลมาเก็บในตัวแปรตอนหน้าจอถูกเปิด
    getAllRunDatas();
 
    super.initState();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // แสดง appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 6, 69),
        title: const Text(
          'Run Tracker',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      // ปุ่มลอยอยู่บนหน้าจอด้านล่างตรงกลาง
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          //เปิดไปหน้าจอ AddRunUi() แบบย้อนกลับได้
          //พอย้อนกลับมา ต้องไปดึงข้อมูลมาแสดงใหม่ เพื่อให้การแสดงผลเป็นข้อมูลอัปเดจล่าสุด
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddRunUi(),
            ),
          );
 
          //พอย้อนกับมาก็ให้ไปดึงข้อมูลมาแสดงใหม่
          getAllRunDatas();
        },
        backgroundColor: const Color.fromARGB(255, 8, 6, 69),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      // ส่วนของ body
      body: Center(
        child: Column(
          children: [
            SizedBox(
              height: 30,
            ),
            // แสดงรูป logo.png
            Image.asset(
              'assets/images/logo.png',
              width: MediaQuery.of(context).size.width * 0.4,
              height: MediaQuery.of(context).size.width * 0.4,
              fit: BoxFit.cover,
            ),
            // แสดงข้อความ "วิ่งกันเถอะ"
            Text(
              "วิ่งกันเถอะ",
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.height * 0.028,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 8, 6, 69),
              ),
            ),
            SizedBox(
              height: 30,
            ),
            // แสดงข้อมูลที่ดึงมาจากตาราง run_tb ที่ดึงมาจาก supabase
            Expanded(
              child: ListView.separated(
                itemCount: runDatas?.length ?? 0,
                separatorBuilder: (context, index) => Divider(),
                itemBuilder: (context, index) {
                  //กำหนดหน้าตาของแต่ละรายการว่าหน้าตาอย่างไร ณ ที่นี้ อ. ใช้ ListTile()
                  return ListTile(
                    onTap: () async {
                      //เปิดไปหน้า UpdateDeleteRunUi() แบบย้อนกลับได้
                      //แต่เวลาย้อนกลับมาแล้วอย่าลืมไปดึงข้อมูลมาใหม่
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UpdateDeleteRunUi(
                            runData: runDatas![index],
                          ),
                        ),
                      );
 
                      //ย้อนกลับมาแล้วไปดึงมาใหม่
                      getAllRunDatas();
                    },
                    title: Text(
                      'วิ่งที่ไหน : ${runDatas![index].runWhere}',
                    ),
                    subtitle: Text(
                      'วิ่งไปกี่โล : ${runDatas![index].runDistance} กม.',
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.green,
                    ),
                    //ด้านหน้าแสดงรูป โดยหากรายการใดไม่มีรูปให้แสดงรูป logo.png แทน
                    leading: runDatas?[index].runImageUrl != ''
                      ? Image.network(runDatas![index].runImageUrl!,width:50,height:50,fit: BoxFit.cover)  
                      : Image.asset('assets/images/logo.png',width:50,height:50,fit: BoxFit.cover),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}