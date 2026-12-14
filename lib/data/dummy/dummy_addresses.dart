import '../models/address.dart';

const dummyAddresses = <Address>[
  Address(
    id: 'a1',
    label: 'Rumah',
    recipient: 'Nadia Putri',
    phone: '0812 3456 7890',
    street: 'Jl. Melati No. 12, RT 03/RW 02, Dago, Coblong',
    city: 'Bandung, Jawa Barat · 40135',
    landmark: 'Pagar putih, dekat taman kecil.',
    isPrimary: true,
  ),
  Address(
    id: 'a2',
    label: 'Kantor',
    recipient: 'Nadia Putri',
    phone: '0812 3456 7890',
    street: 'Jl. Dipati Ukur No. 45, Lebakgede, Coblong',
    city: 'Bandung, Jawa Barat · 40132',
    landmark: 'Titipkan di resepsionis lantai dasar.',
  ),
];
