import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';

enum LegalDocumentType { termsOfUse, privacyPolicy, childSafetyStandards }

/// Editorial bottom sheet rendering the Terms of Use, Privacy Policy (Law 25.326),
/// and 18+ / CSAE Safety Standards directly inside the mobile client.
class LegalDocumentSheet extends StatelessWidget {
  const LegalDocumentSheet({required this.type, super.key});

  final LegalDocumentType type;

  static Future<void> show(BuildContext context, LegalDocumentType type) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LegalDocumentSheet(type: type),
    );
  }

  String get _title => switch (type) {
    LegalDocumentType.termsOfUse => 'Términos de uso',
    LegalDocumentType.privacyPolicy => 'Política de privacidad',
    LegalDocumentType.childSafetyStandards =>
      'Estándares de seguridad (+18 y CSAE)',
  };

  String get _subtitle => switch (type) {
    LegalDocumentType.termsOfUse =>
      'Reglas de convivencia, elegibilidad +18 y condiciones del servicio.',
    LegalDocumentType.privacyPolicy =>
      'Protección de datos personales (Ley 25.326 Argentina) y control del usuario.',
    LegalDocumentType.childSafetyStandards =>
      'Exclusividad para mayores de 18 años y tolerancia cero ante explotación o abuso.',
  };

  List<({String heading, String body})> get _sections => switch (type) {
    LegalDocumentType.termsOfUse => const [
      (
        heading: '1. Servicio exclusivo para mayores de 18 años',
        body:
            'El acceso y uso de la plataforma está estrictamente reservado a personas mayores de 18 años. La elegibilidad de edad se verifica en cliente y en servidor; cualquier cuenta que declare o evidencie minoría de edad es bloqueada y eliminada.',
      ),
      (
        heading: '2. Convivencia, reciprocidad y respeto',
        body:
            'Las conversaciones solo se habilitan cuando existe interés mutuo confirmado en servidor. Está prohibido el acoso, la suplantación de identidad, la difusión de datos privados de terceros (doxing), el spam, las estafas y cualquier forma de violencia o intimidación.',
      ),
      (
        heading: '3. Contenido y moderación',
        body:
            'Sos responsable de las fotos y textos que subís a tu perfil. Todas las fotos pasan por estados de revisión antes de mostrarse a otros miembros y podés bloquear o reportar cualquier perfil o conversación en cualquier momento.',
      ),
      (
        heading: '4. Baja voluntaria de cuenta',
        body:
            'Podés cerrar sesión o eliminar tu cuenta y tus datos asociados en cualquier momento desde Mi espacio → Datos de acceso.',
      ),
    ],
    LegalDocumentType.privacyPolicy => const [
      (
        heading: '1. Minimización de datos (Ley 25.326)',
        body:
            'Recolectamos únicamente los datos necesarios para operar tu cuenta, validar mayoría de edad (+18), mostrar tu perfil a personas elegibles y habilitar conexiones mutuas.',
      ),
      (
        heading: '2. Afinidad política opcional y revocable',
        body:
            'La afinidad política se considera dato sensible: nunca viene premarcada, requiere tu consentimiento explícito e informado, no se utiliza para calcular puntajes ideológicos y podés ocultarla o revocarla de inmediato desde Mi espacio → Privacidad y visibilidad (lo que elimina la etiqueta almacenada).',
      ),
      (
        heading: '3. Fotos privadas y limpieza EXIF/GPS',
        body:
            'Las fotos de perfil se almacenan en buckets privados (sin URLs públicas permanentes), se sirven mediante URLs firmadas temporales y nuestro servidor elimina automáticamente los metadatos EXIF, GPS y comentarios antes de guardar cada imagen.',
      ),
      (
        heading: '4. Ubicación por bandas aproximadas',
        body:
            'Nunca mostramos tu dirección ni tus coordenadas exactas a otros usuarios; únicamente se exhibe tu ciudad o zona general y una banda amplia de distancia.',
      ),
      (
        heading: '5. Eliminación definitiva de cuenta y datos',
        body:
            'Desde Mi espacio → Datos de acceso → Eliminar mi cuenta y datos podés borrar de forma permanente tu usuario de autenticación, perfil, afinidad política, fotos privadas, matches y mensajes.',
      ),
    ],
    LegalDocumentType.childSafetyStandards => const [
      (
        heading: '1. Prohibición absoluta a menores de 18 años',
        body:
            'Esta comunidad es exclusivamente para adultos (+18). Contamos con barrera obligatoria de fecha de nacimiento y validación en base de datos y funciones de servidor que impiden crear perfiles o acceder a fotos sin mayoría de edad.',
      ),
      (
        heading: '2. Tolerancia cero ante CSAE / CSAM',
        body:
            'Mantenemos una política de tolerancia cero absoluta frente a cualquier material, conducta, solicitud o vínculo relacionado con abuso o explotación sexual infantil (CSAE / CSAM).',
      ),
      (
        heading: '3. Herramientas de reporte y acción inmediata',
        body:
            'Cualquier usuario puede reportar perfiles o chats desde el menú de seguridad integrado en cada perfil y conversación, incluyendo la categoría específica de sospecha de menor de edad (+18 obligatorio), además del bloqueo inmediato y unilateral.',
      ),
      (
        heading: '4. Preservación y cooperación legal',
        body:
            'Ante cualquier detección o reporte fundado de CSAE/CSAM o presencia de menores, procedemos a la suspensión inmediata de la cuenta, eliminación del contenido y reporte ante las autoridades competentes conforme a la legislación aplicable.',
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: AppColors.warmPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  EditorialPressable(
                    semanticLabel: 'Cerrar $_title',
                    haptic: EditorialHaptic.selection,
                    borderRadius: BorderRadius.circular(999),
                    minSize: const Size(48, 48),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final section in _sections) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.ink.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.heading,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              section.body,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.78),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
