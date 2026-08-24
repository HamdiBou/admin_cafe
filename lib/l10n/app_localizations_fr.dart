// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Café Admin Pro';

  @override
  String get inventoryTab => 'Inventaire';

  @override
  String get analyticsTab => 'Analyse';

  @override
  String get beanBagsTab => 'Sacs de haricots';

  @override
  String get settingsTab => 'Paramètres';

  @override
  String get notificationsPanel => 'Notifications';

  @override
  String get homeScreen => 'Accueil';

  @override
  String get loginScreen => 'Connexion';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get login => 'Se connecter';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get add => 'Ajouter';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get configureStock => 'Configurer le stock';

  @override
  String get editStockItem => 'Modifier l\'article de stock';

  @override
  String get lowStockOnly => 'Faible stock uniquement';

  @override
  String get searchStockItems => 'Rechercher des articles en stock...';

  @override
  String get quantity => 'Quantité';

  @override
  String get minAlarmThresholdLimit => 'Limite minimale d\'alarme';

  @override
  String get unit => 'Unité (ex. kg, tasses, sacs)';

  @override
  String get adjustmentReason => 'Raison de l\'ajustement (Piste d\'audit)';

  @override
  String get adjustmentReasonHint => 'ex. correction de comptage physique, gaspillage';

  @override
  String get adjustmentReasonRequired => 'Une raison d\'ajustement est requise pour les modifications manuelles';

  @override
  String get inventoryConfigCreated => 'Configuration d\'inventaire créée !';

  @override
  String stockAdjusted(Object reason) {
    return 'Stock ajusté : raison \"$reason\" enregistrée avec succès !';
  }

  @override
  String get deleteInventoryConfig => 'Supprimer la configuration d\'inventaire';

  @override
  String get deleteInventoryConfigConfirm => 'Êtes-vous sûr de vouloir supprimer cette configuration de niveau d\'inventaire ?';

  @override
  String get noStockItemsMatched => 'Aucun article en stock ne correspond aux critères de filtrage.';

  @override
  String get stockLevel => 'Niveau de stock :';

  @override
  String get threshold => 'Seuil :';

  @override
  String get lowStock => 'STOCK FAIBLE';

  @override
  String get manualAdjustment => 'Ajustement manuel';

  @override
  String get updatingStockFor => 'Mise à jour du stock pour :';

  @override
  String get linkedArticleProduct => 'Article lié';

  @override
  String get product => 'Produit';

  @override
  String get quantityRequired => 'La quantité est requise';

  @override
  String get enterValidNumber => 'Entrez un nombre valide';

  @override
  String get quantityMustBePositive => 'La quantité doit être positive';

  @override
  String get thresholdRequired => 'Le seuil est requis';

  @override
  String get thresholdMustBePositive => 'Le seuil doit être positif';

  @override
  String get unitRequired => 'L\'unité est requise';

  @override
  String get profitTrackingEnabled => 'Suivi des bénéficies activé';

  @override
  String get profitTrackingExplanation => 'Les articles comprennent désormais un champ \"coût\", permettant des calculs réels de marge bénéficiaire sous la forme (prix - coût) pour les articles vendables et le suivi des coûts pour les matières premières.';

  @override
  String get profitAndSales => 'Bénéfices & Ventes';

  @override
  String get stockMatrix => 'Matrice de stock';

  @override
  String get bestSellers => 'Meilleures ventes';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get thisMonth => 'Ce mois';

  @override
  String get custom => 'Personnalisé';

  @override
  String get revenueFlowOverTime => 'Flux de revenu au fil du temps';

  @override
  String get byQuantitySold => 'Par quantité vendue';

  @override
  String get byRevenue => 'Par revenu';

  @override
  String get minimumThresholdLimit => 'Limite minimale de seuil :';

  @override
  String get refillRequired => 'REAPPROVISIONNEMENT REQUIS';

  @override
  String get healthy => 'SAIN';

  @override
  String get cafeAdminHub => 'Café Admin Hub';

  @override
  String get manageMonitorSupervise => 'Gérer, surveiller et superviser les activités du café';

  @override
  String get adminLogin => 'Connexion administrateur';

  @override
  String get pinQuickLogin => 'Connexion rapide par code PIN';

  @override
  String get adminEmail => 'Email administrateur';

  @override
  String get enterEmployeePin => 'Entrer le code PIN de l\'employé';

  @override
  String get signIn => 'Se connecter';

  @override
  String get demoSandboxNotice => 'Pour les tests en mode bac à sable, vous pouvez vous connecter avec un PIN (ex. 1234 ou mock)';

  @override
  String get pleaseEnterEmailPassword => 'Veuillez entrer l\'email et le mot de passe';

  @override
  String get pleaseEnterValidPin => 'Veuillez entrer un code PIN valide';
}
