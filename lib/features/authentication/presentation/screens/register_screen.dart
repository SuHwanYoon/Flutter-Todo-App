// Flutter의 Material Design 위젯과 Riverpod 상태 관리를 위해 필요한 패키지들을 가져옵니다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/router/routes.dart';
import 'package:flutter_todo_app/core/theme/app_styles.dart';
import 'package:flutter_todo_app/core/utils/size_config.dart';
import 'package:flutter_todo_app/core/widgets/async_value_ui.dart';
import 'package:flutter_todo_app/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:flutter_todo_app/features/authentication/presentation/widgets/common_text_field.dart';
import 'package:go_router/go_router.dart';

// RegisterScreen은 ConsumerStatefulWidget입니다.
// StatefulWidget처럼 동적인 상태를 가질 수 있으면서, 동시에 Riverpod의 Provider와 상호작용할 수 있습니다.
// 이를 통해 회원가입 로직 처리 후 상태를 업데이트하는 등의 작업을 쉽게 할 수 있습니다.
class RegisterScreen extends ConsumerStatefulWidget {
  // 생성자. super.key는 부모 클래스에 key를 전달하는 역할을 합니다.
  const RegisterScreen({super.key});

  // ConsumerStatefulWidget은 ConsumerState 객체를 생성하는 createState() 메소드를 구현해야 합니다.
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

// _RegisterScreenState 클래스는 RegisterScreen 위젯의 상태를 관리합니다.
// ConsumerState를 상속받아 'ref' 객체를 사용할 수 있습니다.
// 'ref'를 사용해 회원가입 기능을 제공하는 Provider를 호출할 수 있습니다.
class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  // 이메일 입력 필드를 제어하기 위한 컨트롤러.
  final _emailEditingController = TextEditingController();
  // 비밀번호 입력 필드를 제어하기 위한 컨트롤러.
  final _passwordEditingController = TextEditingController();

  // 에러 상태 변수들
  String? _emailError;
  String? _passwordError;

  // 회원가입 검증 및 실행을 위한 메서드입니다.
  void _validateDetails() {
    // 입력된 이메일과 비밀번호의 앞뒤 공백을 제거합니다.
    String email = _emailEditingController.text.trim();
    String password = _passwordEditingController.text.trim();
    // 이메일 또는 비밀번호가 비어있는 경우, 필드에 에러 메시지를 표시합니다.
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _emailError = email.isEmpty ? context.l10n.validationRequiredField : null;
        _passwordError = password.isEmpty
            ? context.l10n.validationRequiredField
            : null;
      });
    } else {
      // 이메일과 비밀번호가 모두 입력된 경우,
      // 에러 상태를 초기화하고 회원가입을 시도합니다.
      setState(() {
        _emailError = null;
        _passwordError = null;
      });
      ref
          .read(authControllerProvider.notifier)
          .createUserWithEmailAndPassword(email: email, password: password);
    }
  }

  @override
  void initState() {
    super.initState();
    _emailEditingController.addListener(_clearEmailError);
    _passwordEditingController.addListener(_clearPasswordError);
  }

  @override
  // 위젯이 화면에서 사라질 때 호출되는 메소드입니다.
  // 컨트롤러들이 더 이상 필요 없을 때 메모리 누수를 방지하기 위해 dispose()를 호출해 리소스를 해제합니다.
  void dispose() {
    _emailEditingController.removeListener(_clearEmailError);
    _passwordEditingController.removeListener(_clearPasswordError);
    _emailEditingController.dispose();
    _passwordEditingController.dispose();
    super.dispose();
  }

  void _clearEmailError() {
    if (_emailError != null) {
      setState(() => _emailError = null);
    }
  }

  void _clearPasswordError() {
    if (_passwordError != null) {
      setState(() => _passwordError = null);
    }
  }

  // build 메소드는 이 화면의 UI를 구성합니다.
  // 여기서는 build메서드를 Scaffold 위젯으로 감싸고, AppBar를 추가하여 화면 상단에 앱 바를 표시합니다.
  @override
  Widget build(BuildContext context) {
    // 화면 크기에 따라 위젯 크기를 동적으로 조절하기 위해 SizeConfig를 초기화합니다.
    SizeConfig.init(context);

    // authControllerProvider를 구독하여 인증 상태(state)의 변화를 감지합니다.
    // ref.watch는 provider의 상태가 변경될 때마다 build 메서드를 다시 실행하여 UI를 업데이트합니다.
    final state = ref.watch(authControllerProvider);

    // authControllerProvider의 상태 변화를 감지하지만, UI를 재빌드하지는 않습니다.
    // 주로 화면 전환, 다이얼로그 표시 등 특정 액션을 수행할 때 사용됩니다.
    // `_`는 이전 상태를 의미하며, 여기서는 사용하지 않습니다. `state`는 현재 상태입니다.
    ref.listen<AsyncValue>(authControllerProvider, (_, state) {
      // AsyncValueUi 확장 메서드를 사용하여 에러가 발생했을 때 다이얼로그를 표시합니다.
      state.showAlertDialogOnError(context);
    });

    // Scaffold를 가장 바깥쪽에 두어 화면 전체의 레이아웃을 잡습니다.
    // 회원가입 화면은 항상 라이트 테마 적용
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      child: Scaffold(
        // body의 내용물만 SafeArea로 감싸서 시스템 UI(상태바, 노치 등)를 피하게 합니다.
        body: SafeArea(
          // 화면 전체에 좌우, 상단 여백을 줍니다.
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              SizeConfig.getProportionateWidth(10),
              SizeConfig.getProportionateHeight(50),
              SizeConfig.getProportionateWidth(10),
              0,
            ),
            // 화면 콘텐츠가 길어질 경우 스크롤이 가능하도록 SingleChildScrollView로 감쌉니다.
            // 이렇게 하면 키보드가 올라올 때 UI가 가려져 발생하는 'Bottom Overflow' 오류를 방지할 수 있습니다.
            child: SingleChildScrollView(
              // 위젯들을 세로로 배치하기 위해 Column 위젯을 사용합니다.
              child: Column(
                children: [
                  // 화면 상단의 제목 텍스트입니다.
                  Text(
                    context.l10n.createAccountTitle,
                    style: Appstyles.titleTextStyle,
                  ),
                  // 위젯들 사이에 수직 간격을 주기 위한 SizedBox입니다.
                  SizedBox(height: SizeConfig.getProportionateHeight(25)),
                  // 이메일 입력을 위한 공통 텍스트 필드 위젯입니다.
                  CommonTextField(
                    hintText: context.l10n.emailHint,
                    textInputType: TextInputType.emailAddress,
                    controller: _emailEditingController,
                    errorText: _emailError,
                  ),
                  SizedBox(height: SizeConfig.getProportionateHeight(10)),
                  // 비밀번호 입력을 위한 공통 텍스트 필드 위젯입니다.
                  // obscureText를 true로 설정하여 입력 내용이 가려지도록 합니다.
                  CommonTextField(
                    hintText: context.l10n.passwordHint,
                    textInputType: TextInputType.text,
                    obscureText: true,
                    controller: _passwordEditingController,
                    errorText: _passwordError,
                  ),
                  SizedBox(height: SizeConfig.getProportionateHeight(25)),
                  // InkWell 위젯은 자식 위젯에 탭 효과(물결 효과)를 추가합니다.
                  InkWell(
                    // 탭했을 때 실행될 로직을 여기에 작성합니다. 지금은 비어있습니다.
                    onTap: _validateDetails,
                    // 버튼의 모양을 정의하는 Container 위젯입니다.
                    child: Container(
                      alignment: Alignment.center,
                      height: SizeConfig.getProportionateHeight(50),
                      width: SizeConfig.screenWidth,
                      // 버튼의 배경색과 모서리 둥글기를 설정합니다.
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      // 버튼 내부에 표시될 텍스트입니다.
                      // state.isLoading이 true면 로딩 인디케이터를,
                      //아니면 'Sign Up' 텍스트를 표시합니다.
                      child: state.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              context.l10n.signUpButton,
                              style: Appstyles.normalTextStyle.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 25,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: SizeConfig.getProportionateHeight(40)),
                  // 이미 계정이 있는 사용자를 위한 로그인 화면 이동 UI입니다.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        context.l10n.alreadyHaveAccount,
                        style: Appstyles.normalTextStyle,
                      ),
                      // GestureDetector는 터치 이벤트를 감지하는 위젯입니다.
                      // 'Sign In' 텍스트를 터치하면 로그인 화면으로 이동합니다.
                      GestureDetector(
                        onTap: () {
                          // GoRouter를 사용하여 이름이 지정된 라우트('signIn')로 화면을 전환합니다.
                          context.goNamed(AppRoutes.signIn.name);
                        },
                        child: Text(
                          context.l10n.signInLink,
                          style: Appstyles.normalTextStyle.copyWith(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
