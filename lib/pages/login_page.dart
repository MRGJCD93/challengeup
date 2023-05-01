import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase(
    'https://8b09-2800-484-d382-84bc-e9d0-5a6c-b99d-b959.ngrok-free.app');

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  Duration get loginTime => const Duration(milliseconds: 2250);

  Future<String?> _authUser(LoginData data) {
    return Future.delayed(loginTime).then((_) async {
      try {
        await pb.collection('users').authWithPassword(
              data.name,
              data.password,
            );
        // after the above you can also access the auth data from the authStore
        if (pb.authStore.isValid) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool("SHARED_LOGGED", true);
          await prefs.setString("SHARED_USER", data.name);
          await prefs.setString("SHARED_PASSWORD", pb.authStore.token);
          await prefs.setString("SHARED_ID", pb.authStore.model.id);
        } else {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool("SHARED_LOGGED", false);
          await prefs.setString("SHARED_USER", '');
          await prefs.setString("SHARED_PASSWORD", '');
          await prefs.setString("SHARED_ID", '');
        }
        return null;
      } catch (e) {
        return 'Invalid email or password';
      }
    });
  }

  Future<String?> _signupUser(SignupData data) {
    return Future.delayed(loginTime).then((_) async {
      final body = <String, dynamic>{
        "email": data.name,
        "emailVisibility": true,
        "password": data.password,
        "passwordConfirm": data.password,
        "name": data.additionalSignupData?.entries.first.value.toLowerCase(),
        "lastname": data.additionalSignupData?.entries.last.value.toLowerCase(),
        "block": false
      };
      try {
        await pb.collection('users').create(body: body);
        await pb.collection('users').requestVerification(data.name.toString());
        return null;
      } catch (e) {
        return 'Already registered user';
      }
    });
  }

  Future<String?> _recoverPassword(String name) {
    return Future.delayed(loginTime).then((_) async {
      try {
        await pb.collection('users').requestPasswordReset(name);
        return null;
      } catch (e) {
        return 'An error has occurred';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FlutterLogin(
      title: '',
      logo: const AssetImage('assets/images/challengeup.png'),
      onLogin: _authUser,
      onSignup: _signupUser,
      onSubmitAnimationCompleted: () {
        Navigator.pushNamed(context, '/');
      },
      messages: LoginMessages(
          loginButton: 'Iniciar sesion',
          signupButton: 'Registrate',
          forgotPasswordButton: '¿Olvido la contraseña?',
          passwordHint: 'Contraseña',
          confirmPasswordHint: 'Confirmar contraseña',
          goBackButton: 'Volver',
          additionalSignUpSubmitButton: 'Enviar',
          additionalSignUpFormDescription:
              'Llena estos datos para completar tu registro',
          confirmPasswordError: 'Las contraseñas no coinciden',
          recoverPasswordButton: 'recuperar',
          recoverPasswordIntro: 'Restablecer su contraseña aquí',
          recoverPasswordDescription:
              'Le enviaremos su contraseña sin formato a esta cuenta de correo electrónico.',
          recoverCodePasswordDescription:
              'Le enviaremos un código de recuperación de contraseña a su correo electrónico.'),
      onRecoverPassword: _recoverPassword,
      theme: LoginTheme(
        primaryColor: Colors.amber,
        accentColor: Colors.amber,
      ),
      loginAfterSignUp: false,
      // ignore: prefer_const_literals_to_create_immutables
      additionalSignupFields: [
        UserFormField(
          keyName: 'Nombres',
          fieldValidator: (value) {
            if (value == null || value == '') {
              return "Required";
            }
            return null;
          },
        ),
        UserFormField(
          keyName: 'Apellidos',
          fieldValidator: (value) {
            if (value == null || value == '') {
              return "Required";
            }
            return null;
          },
        ),
      ],
      termsOfService: [
        TermOfService(
          id: 'general-term',
          mandatory: true,
          text: 'Terminos y privacidad',
          linkUrl: 'https://github.com/NearHuscarl/flutter_login',
        ),
      ],
    );
  }
}
