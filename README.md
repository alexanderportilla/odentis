# Odentis

Odentis es una aplicación Flutter para gestión clínica odontológica. Incluye
pacientes, agenda, catálogo de tratamientos y un odontograma FDI de 32 piezas.
Los datos se almacenan localmente en SQLite en el dispositivo.

## Arquitectura

La aplicación separa modelos, acceso a datos, estado y presentación:

- `lib/models/`: modelos y serialización.
- `lib/data/`: contrato de repositorio, implementación en memoria y SQLite.
- `lib/state/`: controlador y estado de la aplicación.
- `lib/screens/`: pantallas principales.
- `lib/widgets/`: componentes reutilizables y formularios.
- `lib/theme/`: colores y tema visual.

## Requisitos y comandos

El proyecto declara Dart `>=3.3.0 <4.0.0`; ha sido validado con Flutter
3.50.3 y Dart 3.14.3.

```sh
flutter pub get
flutter run
flutter analyze
flutter test --coverage
```

## Firma y compilación Android Release

Genera un keystore privado desde la raíz del proyecto:

```sh
keytool -genkeypair -v \
  -keystore android/odentis-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias odentis
```

Copia `android/key.properties.example` como `android/key.properties` y
completa localmente `storePassword`, `keyPassword`, `keyAlias` y `storeFile`.
Para el keystore del ejemplo, configura `storeFile=odentis-release.jks`; esa
ruta se resuelve desde el directorio `android/`. No guardes el keystore ni
las credenciales en el repositorio. La compilación Release falla explícitamente
si faltan propiedades o el archivo de keystore no existe.

```sh
flutter build apk --release
flutter build appbundle --release
```

## Alcance y seguridad

El almacenamiento actual es local al dispositivo; no hay backend ni
sincronización remota. Si se despliega con datos clínicos reales en red, se
requiere integrar un backend con autenticación, control de acceso basado en
roles y cumplimiento de la normativa aplicable.
# odentis
# odentis
