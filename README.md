# Servipag Mockup iPhone (SwiftUI)

Mockup moderno estilo startup/digital para presentar una app tipo Servipag:
- Login con Face ID o clave
- Dashboard con cuentas (MetroGAS, Enel, TAG, Entel, Aguas Andinas)
- Pago simple con TC o TD
- Selector de pasarela (Fintoc / DemoPay)
- Comprobante de pago

## Ubicacion
- Proyecto Xcode: `/Users/vicentetorres/Desktop/documentos/servipag/ServipagMockup.xcodeproj`
- Codigo fuente: `/Users/vicentetorres/Desktop/documentos/servipag/ServipagMockup`

## Abrir y ejecutar
1. Abre `ServipagMockup.xcodeproj` en Xcode.
2. Selecciona un simulador iPhone (ejemplo: iPhone 16).
3. Presiona Run (`Cmd + R`).

## Credenciales demo
- Clave: `1234`
- Face ID: disponible si el simulador/dispositivo lo soporta.

## Estado tecnico
- Proyecto compilando OK en CLI (`xcodebuild`) para `generic/platform=iOS`.
- Incluye esquema compartido `ServipagMockup`.

## Integracion real con Fintoc
Para produccion no conectes Fintoc directo desde iOS con credenciales privadas.
Arquitectura recomendada:
1. iOS envia solicitud de pago a tu backend.
2. Backend crea/transa con Fintoc y valida estado.
3. Backend responde resultado firmado al iOS.
