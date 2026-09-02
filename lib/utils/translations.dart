import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

extension StringTr on String {
  String tr(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final lang = settings.language;
    final dictionary = _translations[lang] ?? _translations['id']!;
    return dictionary[this] ?? this;
  }
}

const Map<String, Map<String, String>> _translations = {
  'id': {
    // App
    'Home': 'Beranda',
    'Analytics': 'Analisis',
    'Settings': 'Pengaturan',

    // Account
    'ACCOUNT': 'AKUN',
    'Signed in as': 'Masuk sebagai',
    'Sign in with Google': 'Masuk dengan Google',
    'Connect to Google Drive': 'Hubungkan ke Google Drive',
    'Sign Out': 'Keluar',
    'Sign In': 'Masuk',
    'Signed out': 'Berhasil keluar',

    // Preferences
    'PREFERENCES': 'PREFERENSI',
    'Manage Categories': 'Kelola Kategori',
    'Add or remove transaction categories': 'Tambah atau hapus kategori transaksi',
    'Manage Wallets': 'Kelola Dompet',
    'Add or remove wallets': 'Tambah atau hapus dompet',
    'Dark Mode': 'Mode Gelap',
    'Toggle dark mode appearance': 'Ganti tampilan ke mode gelap',
    'Language': 'Bahasa',
    'Change app language': 'Ubah bahasa aplikasi',

    // Reminder
    'REMINDER': 'PENGINGAT',
    'Daily Reminder': 'Pengingat Harian',
    'Active at': 'Aktif pada',
    'Remind to record expenses': 'Ingatkan untuk mencatat pengeluaran',
    'Reminder Time': 'Waktu Pengingat',
    'Alarm permission denied. Please enable "Alarms & reminders" in app settings.': 'Izin alarm ditolak. Harap aktifkan "Alarm & pengingat" di pengaturan aplikasi.',
    'Notification permission denied. Please enable notifications in app settings.': 'Izin notifikasi ditolak. Harap aktifkan notifikasi di pengaturan aplikasi.',
    'Reminder activated at': 'Pengingat diaktifkan pada',
    'Reminder disabled': 'Pengingat dinonaktifkan',
    'Reminder updated to': 'Pengingat diperbarui ke',

    // Data
    'DATA': 'DATA',
    'Backup to Google Drive': 'Cadangkan ke Google Drive',
    'Upload your data to the cloud': 'Unggah data kamu ke cloud',
    'Please sign in with Google first': 'Silakan masuk dengan Google dulu',
    'Backup Completed!': 'Pencadangan Selesai!',
    'Restore from Google Drive': 'Pulihkan dari Google Drive',
    'Download backup from the cloud': 'Unduh cadangan dari cloud',
    'No backups found on Google Drive': 'Tidak ada cadangan di Google Drive',
    'Select Backup': 'Pilih Cadangan',
    'Cancel': 'Batal',
    'Restore data?': 'Pulihkan data?',
    'This will replace all current data with the backup.': 'Ini akan menggantikan semua data saat ini dengan data cadangan.',
    'Restore': 'Pulihkan',
    'Restore Completed!': 'Pemulihan Selesai!',
    'Restore Failed': 'Pemulihan Gagal',
    'Export to Excel': 'Ekspor ke Excel',
    'Download your data as .xlsx file': 'Unduh datamu sebagai file .xlsx',
    'Excel Exported!': 'Excel Diekspor!',
    'Unknown date': 'Tanggal tidak diketahui',

    // Security
    'SECURITY': 'KEAMANAN',
    'App PIN Lock': 'Kunci PIN Aplikasi',
    'PIN is active': 'PIN aktif',
    'Protect your data with a PIN': 'Lindungi datamu dengan PIN',
    'PIN Lock disabled': 'Kunci PIN dinonaktifkan',
    'Change PIN': 'Ubah PIN',
    'Update your security PIN': 'Perbarui PIN keamanan kamu',
    'Create PIN': 'Buat PIN',
    'Save': 'Simpan',
    'PIN enabled!': 'PIN diaktifkan!',
    'PIN updated!': 'PIN diperbarui!',
    'Enter current PIN': 'Masukkan PIN saat ini',
    'Enter new PIN': 'Masukkan PIN baru',
    'Incorrect PIN': 'PIN salah',
    'Verify PIN': 'Verifikasi PIN',
    'ALL TIME': 'SEMUA WAKTU',
    'All Time': 'Semua Waktu',
    'Monthly Net': 'Arus Kas Bulan Ini',
    'Net this month': 'Sisa bulan ini',
    'OK': 'OK',
    'Success': 'Berhasil',
    'Error': 'Kesalahan',
    'ENTER PIN': 'MASUKKAN PIN',
    'INCORRECT PIN': 'PIN SALAH',

    // About
    'ABOUT': 'TENTANG',
    'App Version': 'Versi Aplikasi',

    // Transaction
    'Add Transaction': 'Tambah Transaksi',
    'Edit Transaction': 'Edit Transaksi',
    'Amount': 'Jumlah',
    'AMOUNT': 'JUMLAH',
    'Date': 'Tanggal',
    'DATE': 'TANGGAL',
    'Category': 'Kategori',
    'CATEGORY': 'KATEGORI',
    'Wallet': 'Dompet',
    'WALLET': 'DOMPET',
    'FROM WALLET': 'DARI DOMPET',
    'TO WALLET': 'KE DOMPET',
    'Notes': 'Catatan (Opsional)',
    'NOTES (optional)': 'CATATAN (opsional)',
    'Income': 'Pemasukan',
    'INCOME': 'PEMASUKAN',
    'Expense': 'Pengeluaran',
    'EXPENSE': 'PENGELUARAN',
    'Transfer': 'Transfer',
    'TYPE': 'TIPE',
    'Please enter an amount': 'Harap masukkan jumlah',
    'Please select a category': 'Harap pilih kategori',
    'Enter amount': 'Masukkan jumlah',
    'Select wallet': 'Pilih dompet',
    'Select destination': 'Pilih tujuan',
    'Select category': 'Pilih kategori',
    'Source and destination wallets must be different': 'Dompet asal dan tujuan harus berbeda',
    'SAVE TRANSACTION': 'SIMPAN TRANSAKSI',
    'UPDATE TRANSACTION': 'PERBARUI TRANSAKSI',
    'Add a note...': 'Tambah catatan...',
    'Category name': 'Nama kategori',
    'Add': 'Tambah',
    'Enter a valid number': 'Masukkan angka yang valid',

    // Home
    'Total Balance': 'Total Saldo',
    'TOTAL BALANCE': 'TOTAL SALDO',
    'Recent Transactions': 'Transaksi Terakhir',
    'RECENT TRANSACTIONS': 'TRANSAKSI TERAKHIR',
    'See All': 'Lihat Semua',
    'All Wallets': 'Semua Dompet',
    'No transactions yet': 'Belum ada transaksi',
    'Tap + to add your first record': 'Tekan + untuk mulai mencatat',
    'items': 'item',
    'DELETE': 'HAPUS',
    'Delete this transaction?': 'Hapus transaksi ini?',
    'Delete': 'Hapus',
    'Search transactions...': 'Cari transaksi...',

    // Wallet Management
    'Edit Wallet': 'Edit Dompet',
    'Add Wallet': 'Tambah Dompet',
    'Name': 'Nama',
    'Type': 'Tipe',
    'Currency Symbol': 'Simbol Mata Uang',
    'Initial Balance': 'Saldo Awal',
    'Wallet Name': 'Nama Dompet',
    'No wallets found.': 'Tidak ada dompet.',
    'Delete Wallet?': 'Hapus Dompet?',
    'Are you sure you want to delete "%s"? Transactions linked to this wallet will be moved to the default "Tunai" wallet.': 'Apakah Anda yakin ingin menghapus "%s"? Transaksi yang tertaut ke dompet ini akan dipindahkan ke dompet default "Tunai".',

    // Category Management
    'Edit Category': 'Edit Kategori',
    'Add Category': 'Tambah Kategori',
    'Category Name': 'Nama Kategori',
    'No categories found.': 'Kategori tidak ditemukan.',
    'Delete Category?': 'Hapus Kategori?',
    'Are you sure you want to delete "%s"?': 'Apakah Anda yakin ingin menghapus "%s"?',

    // Notification
    'Have you recorded your expenses today?': 'Sudahkah Anda mencatat pengeluaran hari ini?',

    // Default Categories & Types
    'Food': 'Makanan',
    'Transport': 'Transportasi',
    'Entertainment': 'Hiburan',
    'Bills': 'Tagihan',
    'Other': 'Lainnya',
    'Salary': 'Gaji',
    'Gift': 'Hadiah',
    'Investment': 'Investasi',
    
    // Default Wallets & Types
    'Cash': 'Uang Tunai',
    'Bank': 'Bank',
    'Digital': 'Digital',
    'Tunai': 'Tunai',
    'Rekening Bank': 'Rekening Bank',
    'E-Wallet': 'E-Wallet',

    // Language
    'Language changed to English': 'Bahasa diubah ke Bahasa Indonesia',
  },
  'en': {
    // App
    'Home': 'Home',
    'Analytics': 'Analytics',
    'Settings': 'Settings',

    // Account
    'ACCOUNT': 'ACCOUNT',
    'Signed in as': 'Signed in as',
    'Sign in with Google': 'Sign in with Google',
    'Connect to Google Drive': 'Connect to Google Drive',
    'Sign Out': 'Sign Out',
    'Sign In': 'Sign In',
    'Signed out': 'Signed out',

    // Preferences
    'PREFERENCES': 'PREFERENCES',
    'Manage Categories': 'Manage Categories',
    'Add or remove transaction categories': 'Add or remove transaction categories',
    'Manage Wallets': 'Manage Wallets',
    'Add or remove wallets': 'Add or remove wallets',
    'Dark Mode': 'Dark Mode',
    'Toggle dark mode appearance': 'Toggle dark mode appearance',
    'Language': 'Language',
    'Change app language': 'Change app language',

    // Reminder
    'REMINDER': 'REMINDER',
    'Daily Reminder': 'Daily Reminder',
    'Active at': 'Active at',
    'Remind to record expenses': 'Remind to record expenses',
    'Reminder Time': 'Reminder Time',
    'Alarm permission denied. Please enable "Alarms & reminders" in app settings.': 'Alarm permission denied. Please enable "Alarms & reminders" in app settings.',
    'Notification permission denied. Please enable notifications in app settings.': 'Notification permission denied. Please enable notifications in app settings.',
    'Reminder activated at': 'Reminder activated at',
    'Reminder disabled': 'Reminder disabled',
    'Reminder updated to': 'Reminder updated to',

    // Data
    'DATA': 'DATA',
    'Backup to Google Drive': 'Backup to Google Drive',
    'Upload your data to the cloud': 'Upload your data to the cloud',
    'Please sign in with Google first': 'Please sign in with Google first',
    'Backup Completed!': 'Backup Completed!',
    'Restore from Google Drive': 'Restore from Google Drive',
    'Download backup from the cloud': 'Download backup from the cloud',
    'No backups found on Google Drive': 'No backups found on Google Drive',
    'Select Backup': 'Select Backup',
    'Cancel': 'Cancel',
    'Restore data?': 'Restore data?',
    'This will replace all current data with the backup.': 'This will replace all current data with the backup.',
    'Restore': 'Restore',
    'Restore Completed!': 'Restore Completed!',
    'Restore Failed': 'Restore Failed',
    'Export to Excel': 'Export to Excel',
    'Download your data as .xlsx file': 'Download your data as .xlsx file',
    'Excel Exported!': 'Excel Exported!',
    'Unknown date': 'Unknown date',

    // Security
    'SECURITY': 'SECURITY',
    'App PIN Lock': 'App PIN Lock',
    'PIN is active': 'PIN is active',
    'Protect your data with a PIN': 'Protect your data with a PIN',
    'PIN Lock disabled': 'PIN Lock disabled',
    'Change PIN': 'Change PIN',
    'Update your security PIN': 'Update your security PIN',
    'Create PIN': 'Create PIN',
    'Save': 'Save',
    'PIN enabled!': 'PIN enabled!',
    'PIN updated!': 'PIN updated!',
    'Enter current PIN': 'Enter current PIN',
    'Enter new PIN': 'Enter new PIN',
    'Incorrect PIN': 'Incorrect PIN',
    'Verify PIN': 'Verify PIN',
    'ALL TIME': 'ALL TIME',
    'All Time': 'All Time',
    'Monthly Net': 'Monthly Net',
    'Net this month': 'Net this month',
    'OK': 'OK',
    'Success': 'Success',
    'Error': 'Error',
    'ENTER PIN': 'ENTER PIN',
    'INCORRECT PIN': 'INCORRECT PIN',

    // About
    'ABOUT': 'ABOUT',
    'App Version': 'App Version',

    // Transaction
    'Add Transaction': 'Add Transaction',
    'Edit Transaction': 'Edit Transaction',
    'Amount': 'Amount',
    'AMOUNT': 'AMOUNT',
    'Date': 'Date',
    'DATE': 'DATE',
    'Category': 'Category',
    'CATEGORY': 'CATEGORY',
    'Wallet': 'Wallet',
    'WALLET': 'WALLET',
    'FROM WALLET': 'FROM WALLET',
    'TO WALLET': 'TO WALLET',
    'Notes': 'Notes (Optional)',
    'NOTES (optional)': 'NOTES (optional)',
    'Income': 'Income',
    'INCOME': 'INCOME',
    'Expense': 'Expense',
    'EXPENSE': 'EXPENSE',
    'Transfer': 'Transfer',
    'TYPE': 'TYPE',
    'Please enter an amount': 'Please enter an amount',
    'Please select a category': 'Please select a category',
    'Enter amount': 'Enter amount',
    'Select wallet': 'Select wallet',
    'Select destination': 'Select destination',
    'Select category': 'Select category',
    'Source and destination wallets must be different': 'Source and destination wallets must be different',
    'SAVE TRANSACTION': 'SAVE TRANSACTION',
    'UPDATE TRANSACTION': 'UPDATE TRANSACTION',
    'Add a note...': 'Add a note...',
    'Category name': 'Category name',
    'Add': 'Add',
    'Enter a valid number': 'Enter a valid number',

    // Home
    'Total Balance': 'Total Balance',
    'TOTAL BALANCE': 'TOTAL BALANCE',
    'Recent Transactions': 'Recent Transactions',
    'RECENT TRANSACTIONS': 'RECENT TRANSACTIONS',
    'See All': 'See All',
    'All Wallets': 'All Wallets',
    'No transactions yet': 'No transactions yet',
    'Tap + to add your first record': 'Tap + to add your first record',
    'items': 'items',
    'DELETE': 'DELETE',
    'Delete this transaction?': 'Delete this transaction?',
    'Delete': 'Delete',
    'Search transactions...': 'Search transactions...',

    // Wallet Management
    'Edit Wallet': 'Edit Wallet',
    'Add Wallet': 'Add Wallet',
    'Name': 'Name',
    'Type': 'Type',
    'Currency Symbol': 'Currency Symbol',
    'Initial Balance': 'Initial Balance',
    'Wallet Name': 'Wallet Name',
    'No wallets found.': 'No wallets found.',
    'Delete Wallet?': 'Delete Wallet?',
    'Are you sure you want to delete "%s"? Transactions linked to this wallet will be moved to the default "Tunai" wallet.': 'Are you sure you want to delete "%s"? Transactions linked to this wallet will be moved to the default "Tunai" wallet.',

    // Category Management
    'Edit Category': 'Edit Category',
    'Add Category': 'Add Category',
    'Category Name': 'Category Name',
    'No categories found.': 'No categories found.',
    'Delete Category?': 'Delete Category?',
    'Are you sure you want to delete "%s"?': 'Are you sure you want to delete "%s"?',

    // Notification
    'Have you recorded your expenses today?': 'Have you recorded your expenses today?',

    // Default Categories & Types
    'Food': 'Food',
    'Transport': 'Transport',
    'Entertainment': 'Entertainment',
    'Bills': 'Bills',
    'Other': 'Other',
    'Salary': 'Salary',
    'Gift': 'Gift',
    'Investment': 'Investment',

    // Default Wallets & Types
    'Cash': 'Cash',
    'Bank': 'Bank',
    'Digital': 'Digital',
    'Tunai': 'Cash',
    'Rekening Bank': 'Bank Account',
    'E-Wallet': 'E-Wallet',

    // Language
    'Language changed to English': 'Language changed to English',
  }
};
