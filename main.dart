import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Run flutterfire configure, then use DefaultFirebaseOptions.
  runApp(const App());
}
const red = Color(0xFFE50914);
class App extends StatelessWidget {
  const App({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'FF MAX Tournament Pro',
    theme:ThemeData(brightness:Brightness.dark, scaffoldBackgroundColor:const Color(0xFF090909),
      colorScheme:ColorScheme.fromSeed(seedColor:red,brightness:Brightness.dark)),
    home:const Gate());
}
class Gate extends StatelessWidget {
  const Gate({super.key});
  @override Widget build(BuildContext context)=>StreamBuilder<User?>(
    stream:FirebaseAuth.instance.authStateChanges(),
    builder:(c,s)=>s.connectionState==ConnectionState.waiting
      ? const Scaffold(body:Center(child:CircularProgressIndicator()))
      : s.data==null ? const Login() : const Home());
}
class Login extends StatefulWidget { const Login({super.key}); @override State<Login> createState()=>_LoginState(); }
class _LoginState extends State<Login>{
 final email=TextEditingController(), pass=TextEditingController(); bool signup=false,busy=false; String? error;
 Future<void> go() async { setState(()=>{busy=true,error=null}); try {
  if(signup){await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:pass.text);}
  else {await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:pass.text);}
 } on FirebaseAuthException catch(e){setState(()=>error=e.message??e.code);} finally{if(mounted)setState(()=>busy=false);} }
 @override Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(
  crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   const Icon(Icons.sports_esports,color:red,size:70),
   const Text('FF MAX TOURNAMENT PRO',textAlign:TextAlign.center,style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
   const SizedBox(height:24),TextField(controller:email,decoration:const InputDecoration(labelText:'Email')),
   const SizedBox(height:12),TextField(controller:pass,obscureText:true,decoration:const InputDecoration(labelText:'Password')),
   if(error!=null) Text(error!,style:const TextStyle(color:Colors.redAccent)),
   const SizedBox(height:16),FilledButton(style:FilledButton.styleFrom(backgroundColor:red),
    onPressed:busy?null:go,child:Text(busy?'PLEASE WAIT':signup?'CREATE PLAYER ACCOUNT':'LOGIN')),
   TextButton(onPressed:()=>setState(()=>signup=!signup),child:Text(signup?'Already registered? Login':'New player? Register'))
  ]))));
}
class Home extends StatelessWidget { const Home({super.key});
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('FF MAX Tournament Pro'),
 actions:[IconButton(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout))]),
 body:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('tournaments').where('status',isEqualTo:'upcoming').snapshots(),
 builder:(c,s){if(s.hasError)return Center(child:Text('Firestore setup needed: ${s.error}'));if(!s.hasData)return const Center(child:CircularProgressIndicator());
 final docs=s.data!.docs;return ListView(padding:const EdgeInsets.all(16),children:[
 Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFF291014),borderRadius:BorderRadius.circular(16),border:Border.all(color:red)),
 child:const Text('PLAY • COMPETE • WIN\nFree-entry tournaments supported by sponsors.',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold))),
 const Padding(padding:EdgeInsets.symmetric(vertical:18),child:Text('UPCOMING TOURNAMENTS',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),
 if(docs.isEmpty)const Text('No tournaments published yet. Check back soon.'),
 ...docs.map((d){final t=d.data();return Card(child:ListTile(leading:const Icon(Icons.emoji_events,color:red),
 title:Text('${t['title']??'Tournament'}'),subtitle:Text('${t['mode']??'Solo'} • ${t['scheduleText']??'Schedule TBA'}\n${t['prizeDescription']??'Sponsor-funded prizes'}'),
 isThreeLine:true,onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Details(id:d.id,data:t)))));})
 ]);}));
}}
class Details extends StatelessWidget { final String id; final Map<String,dynamic> data; const Details({super.key,required this.id,required this.data});
 Future<void> join(BuildContext c)async{final u=FirebaseAuth.instance.currentUser;if(u==null)return;
 await FirebaseFirestore.instance.collection('tournaments').doc(id).collection('participants').doc(u.uid).set({'uid':u.uid,'email':u.email,'joinedAt':FieldValue.serverTimestamp()});
 if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('Free tournament join request submitted')));}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Tournament details')),body:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text('${data['title']??'Tournament'}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
 const SizedBox(height:12),Text('Mode: ${data['mode']??'Solo'}'),Text('Schedule: ${data['scheduleText']??'TBA'}'),
 Text('Slots: ${data['slots']??'TBA'}'),const SizedBox(height:12),Text('${data['prizeDescription']??'Sponsor-funded prize details TBA'}'),
 const Spacer(),SizedBox(width:double.infinity,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:red),onPressed:()=>join(c),child:const Text('JOIN FREE TOURNAMENT')))
 ])));
}
