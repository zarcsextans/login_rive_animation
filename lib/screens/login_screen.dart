import 'package:flutter/material.dart';
import 'package:rive/rive.dart' hide LinearGradient, Image;
import 'dart:async'; //3.1 importar timer
//5.1 Importar Firebase Auth y la pantalla de productos
import 'package:firebase_auth/firebase_auth.dart';
import 'products_screen.dart';
import 'sign_up_screen.dart';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'theme/pastel_theme.dart';
import 'package:flutter/services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
//control para mostrar la contraseña/ocultar la contraseña
   bool _isObsure = true;

//1.1 Crear un controlador de animación Rive
StateMachineController? _controller;
//1.2 SMI: StateMachineInput/ entrada de la máquina de estados
SMIBool? _isChecking;
SMIBool? _isHandsUp;
SMITrigger? _trigSuccess;
SMITrigger? _trigFail;
SMINumber? _numLook;

//3.2 Timer para detener la mirada al dejar de escribir 
Timer? _typingDebounce;

//Crear variables para focusNode
final _emailFocusNode = FocusNode();
final _passwordFocusNode = FocusNode();

//4.1 controllers para panipular el texto excrito por el usuario
final  emailCtrl=TextEditingController();
final passCtrl=TextEditingController();//pregunta de examen: ¿para que sirve el controller? para manipular el texto escrito por el usuario
// se puede usar para obtener el texto escrito por el usuario, para limpiar el campo de texto, para establecer un valor inicial, etc.
//final cvvCtrl=TextEditingController(); 

/*4.2 Errores para mostrar en la UI
String? emailError;
String? passError;
*/

//5.2 Variable para mostrar el CircularProgressIndicator mientras carga
bool _isLoading = false;

 // 4.3 Validadores
  bool isValidEmail(String email) {
    final re = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return re.hasMatch(email);
  }

  /*bool isValidPassword(String pass) {
    // mínimo 8, una mayúscula, una minúscula, un dígito y un especial
    final re = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$',
    );
    return re.hasMatch(pass);
  }*/

  //4.4 Dar acción al botón
  //5.3 Convertir _onLogin en asíncrono (Future<void> ... async)
  Future<void> _onLogin() async {
  final email = emailCtrl.text.trim();
  final pass = passCtrl.text;

  // Cerrar el teclado y bajar las manos del osito
  FocusScope.of(context).unfocus();
  _typingDebounce?.cancel();
  _isHandsUp?.change(false);
  _isChecking?.change(false);
  _numLook?.value = 50.0;

  // Validar únicamente que los campos no estén vacíos
  if (email.isEmpty || pass.isEmpty) {
    _trigFail?.fire();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Completa el correo y la contraseña.'),
      ),
    );
    return;
  }

  // Activar el indicador de carga
  setState(() {
    _isLoading = true;
  });

  try {
    // Autenticar en Firebase
    await Future.delayed(const Duration(seconds: 2));

    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: pass,
    );

    // Apagar loading y activar animación de éxito
    setState(() {
      _isLoading = false;
    });

    _trigSuccess?.fire();

    await Future.delayed(const Duration(seconds: 2));

    // Navegar a la pantalla de productos
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsScreen(),
      ),
    );

  } catch (e) {
    // Credenciales incorrectas: apagar loading y activar fallo
    setState(() {
      _isLoading = false;
    });

    _trigFail?.fire();

    // Mostrar un único mensaje general
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Credenciales inválidas. Verifica tu correo y contraseña.',
        ),
      ),
    );
  }

  }
  static final Future<void> _googleSignInInitialization =
    GoogleSignIn.instance.initialize();

Future<void> _onGoogleSignIn() async {
  FocusScope.of(context).unfocus();

  setState(() {
    _isLoading = true;
  });

  try {
    

    if (kIsWeb) {
  // Mostrar el selector de cuentas de Google.
  final provider = GoogleAuthProvider();

  provider.setCustomParameters({
    'prompt': 'select_account',
  });

  await FirebaseAuth.instance.signInWithPopup(provider);
}

 else {
      // Inicio de sesión con Google en Android.
      await _googleSignInInitialization;

      await GoogleSignIn.instance.signOut();

      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigSuccess?.fire();

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsScreen(),
      ),
    );
  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigFail?.fire();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No se pudo iniciar sesión con Google: ${e.message ?? e.code}',
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigFail?.fire();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No se pudo iniciar sesión con Google. Inténtalo nuevamente.',
        ),
      ),
    );
  }
}
  // Recuperar contraseña mediante Firebase
Future<void> _onForgotPassword() async {
  final resetEmailCtrl = TextEditingController(
    text: emailCtrl.text.trim(),
  );

  try {
    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Recuperar contraseña'),
          content: TextField(
            controller: resetEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              hintText: 'Ingresa tu correo registrado',
              prefixIcon: Icon(Icons.email),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  resetEmailCtrl.text.trim(),
                );
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );

    if (email == null) return;

if (!mounted) return;

if (email.isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Ingresa tu correo electrónico.'),
    ),
  );
  return;
}

    await FirebaseAuth.instance.sendPasswordResetEmail(
      email: email,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Solicitud enviada. Revisa tu correo electrónico.',
        ),
      ),
    );

  } on FirebaseAuthException {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No se pudo enviar el correo de recuperación.',
        ),
      ),
    );

  } finally {
    resetEmailCtrl.dispose();
  }
}

// Inicio de sesión con Microsoft mediante Firebase
Future<void> _onMicrosoftSignIn() async {
  FocusScope.of(context).unfocus();

  setState(() {
    _isLoading = true;
  });

  try {
    final provider = MicrosoftAuthProvider();

provider.setCustomParameters({
  'prompt': 'select_account',
});

if (kIsWeb) {
  // Inicio de sesión desde Chrome
  await FirebaseAuth.instance.signInWithPopup(provider);
} else {
  // Inicio de sesión desde Android
  await FirebaseAuth.instance.signInWithProvider(provider);
}
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigSuccess?.fire();

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsScreen(),
      ),
    );

  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigFail?.fire();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No se pudo iniciar sesión con Microsoft: ${e.message ?? e.code}',
        ),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    _trigFail?.fire();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No se pudo iniciar sesión con Microsoft. Inténtalo nuevamente.',
        ),
      ),
    );
  }
}
//2.2 Crear los listenses(Oyentes/Chismosos)
@override
void initState() {
  super.initState();
  SystemChrome.setEnabledSystemUIMode(
  SystemUiMode.edgeToEdge,
);
  _emailFocusNode.addListener((){
    if (_emailFocusNode.hasFocus) {
      // El campo de correo electrónico tiene el foco
      if (_isHandsUp != null) {
        //ojos sin cerrar en email
        _isHandsUp!.change(false);
        _numLook?.value = 50; // Mira neutral
      }
    }
  });
  _passwordFocusNode.addListener((){ 
    //manos arriba en password
    _isHandsUp?.change(_passwordFocusNode.hasFocus);
  });
}
  @override
  Widget build(BuildContext context) {
    // Obtiene el tamaño de la pantalla
    final Size screenSize = MediaQuery.of(context).size;

return AnnotatedRegion<SystemUiOverlayStyle>(
  value: const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ),
  child: Scaffold(
    backgroundColor: PastelTheme.cream,
    body: SizedBox.expand(
  child: Stack(
    fit: StackFit.expand,
    children: [
    // 1. Fondo degradado de colores pastel
Positioned.fill(
  child: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFD6E7),
          Color(0xFFE6DDFB),
          Color(0xFFD6F0FF),
          Color(0xFFD8F3DC),
        ],
      ),
    ),
  ),
),

// 2. Imagen kawaii ampliada para cubrir los espacios blancos
Positioned.fill(
  child: Container(
    width: double.infinity,
    height: double.infinity,
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/kawaii_supermarket.png'),
        fit: BoxFit.cover,
        alignment: Alignment.center,
      ),
    ),
  ),
),

// 3. Capa pastel transparente
Positioned.fill(
  child: Container(
    color: const Color(0xFFFFEAF2).withValues(alpha: 0.12),
  ),
),
    Positioned.fill(
      child: Container(
        color: Colors.white.withValues(alpha: 0.08),
      ),
    ),


    // 4. Contenido original del login
SingleChildScrollView(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
                SizedBox( //contine la animacion de Rive
                  width: screenSize.width,
                  height: 200,
                  child: RiveAnimation.asset(
                    'assets/login-bear-animation.riv',
                    stateMachines: ['Login Machine'],
                    //1.3 Vincular la animación con el controlador de la máquina de estados
                    onInit:(artboard) {
                      _controller = StateMachineController.fromArtboard(
                        artboard, 
                        'Login Machine',
                      );

                      //1.4 verificar que inicio bien
                     if (_controller == null) return;
                    
                    artboard.addController(_controller!);

                    //vincular las variables 
                    _isChecking = _controller!.findSMI('isChecking');
                    _isHandsUp = _controller!.findSMI('isHandsUp');
                    _trigSuccess = _controller!.findSMI('trigSuccess');
                    _trigFail = _controller!.findSMI('trigFail');
                    _numLook = _controller!.findSMI('numLook');
                    },
                  ),
                ),
                //para separar el RiveAnimation del resto de los elementos
                SizedBox(height: 10),
                // texfield es para elegir el tipo de teclado
                TextField(
                  //4.8 vincular el controller al campo de texto
                  controller: emailCtrl,
                  //2.3 Asignar el foco al campo de texto
                  focusNode: _emailFocusNode,
                  //1.5 Vincular a campos de texto
                  onChanged: (value) {
                    //1.5 Cambiar el valor de la variable de la máquina de estados
                    if(_isHandsUp != null) {
                      // No tapes los ojos cuando escribas en el correo electrónico
                     // _isHandsUp!.change(false);
                    }

                    if(_isChecking == null) return;
                    _isChecking!.change(true);
                    //3.4 Implementar numLook 
                    // Ajustes del 0 al 100
                    // 80 es medida de calibración. Clam es el rango (abrazadera) esto es de examen
                    final look = (value.length /80.0 *100).clamp(0.0, 100.0);
                    _numLook?.value = look;
                    //3.5 Debounce: si vuelve a teclear, reinicia el cotador 
                    _typingDebounce?.cancel();
                    //crear nuevo timer
                    _typingDebounce = Timer(const Duration(seconds: 3), (){
                      // Si se cierra la pantalla(!mounted)
                      if (!mounted) return;
                      _isChecking?.change(false);
                    });
                  },
                  //Para mostrar el teclado de correo electrónico
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: "Email",
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                //contraseña
                TextField(
                  //4.8. vincular el controller al campo de texto
                  controller: passCtrl,
                  //2.3 Asignar el foco al campo de texto
                   focusNode: _passwordFocusNode,
                   onChanged: (value) {
                    //1.5 Cambiar el valor de la variable de la máquina de estados
                    if(_isChecking  != null) {
                      // no tapes los ojos cuando escribas en la contraseña
                     // _isChecking!.change(false);
                    }
                    if(_isHandsUp == null) return;
                    _isHandsUp!.change(true);
                  },
                  obscureText: _isObsure,
                  decoration: InputDecoration(
                    hintText: "Password",
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObsure ? Icons.visibility : Icons.visibility_off),//icono para mostrar la contraseña
                      onPressed: () {
                        //Para refrescar el icono
                        setState(() {
                          _isObsure = !_isObsure;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                SizedBox(height: 10),
                SizedBox(
                  width: screenSize.width,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _onForgotPassword,
                      child: const Text(
                        "Forgot Password?",
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              
                const SizedBox(height: 10),
                                //4.13 Botón de login
                MaterialButton(
                  minWidth: screenSize.width,
                  height: 50,
                  color: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onPressed: _onLogin,
                  //5.9 Mostrar CircularProgressIndicator si está cargando, o el texto Login
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Login',
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              const SizedBox(height: 15),

OutlinedButton.icon(
  onPressed: _isLoading ? null : _onGoogleSignIn,
  
  style: OutlinedButton.styleFrom(
    minimumSize: Size(screenSize.width, 50),
    side: const BorderSide(color: Colors.grey),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  icon: const Icon(
    Icons.g_mobiledata,
    size: 30,
    color: Colors.red,
  ),
  label: const Text(
    'Continue with Google',
    style: TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.w500,
    ),
  ),
),
const SizedBox(height: 12),

OutlinedButton.icon(
  onPressed: _isLoading ? null : _onMicrosoftSignIn,
  style: OutlinedButton.styleFrom(
    minimumSize: Size(screenSize.width, 50),
    side: const BorderSide(color: Colors.grey),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  icon: const Icon(
    Icons.window,
    size: 25,
    color: Colors.blue,
  ),
  label: const Text(
    'Continue with Microsoft',
    style: TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.w500,
    ),
  ),
),
                // ¿No tienes cuenta? Créala
                const SizedBox(height: 20),
                SizedBox(
                  width: screenSize.width,
                  child: Row(
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Register",
                          style: TextStyle(
                            color: Colors.black,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
         ],
    ),
  ),
  ),
);
}


  @override
  void dispose() {
    //4.10 Liberar los controllers
    emailCtrl.dispose();
    passCtrl.dispose();
    //2.4 Liberar los recursos de los focusNode
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    //3.5 Liberar Timer 
    _typingDebounce?.cancel();
    super.dispose();
  }
}