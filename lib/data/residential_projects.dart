import '../models/residence.dart';

class ResidentialProjects {
  static List<Residence> getResidences() {
    return [
      Residence(
        id: 'r1',
        name: 'Aurora Hills',
        location: 'Алматы, Мирас',
        price: 135_000_000.0,
        rating: 4.8,
        status: 'Құрылыс жүріп жатыр',
        imageUrl: 'https://images.unsplash.com/photo-1479839672679-a46483c0e7c8?w=1200&q=80',
        amenities: ['Club house', 'Workout залы', 'Қоршалған аула'],
      ),
      Residence(
        id: 'r2',
        name: 'Esentai Eight',
        location: 'Алматы, Esentai Mall',
        price: 275_000_000.0,
        rating: 4.9,
        status: 'Сату ашық',
        imageUrl: 'https://images.unsplash.com/photo-1449844908441-8829872d2607?w=1200&q=80',
        amenities: ['Concierge', 'Underground паркинг', 'Sky garden'],
      ),
      Residence(
        id: 'r3',
        name: 'Capital Garden',
        location: 'Астана, Триатлон паркі',
        price: 118_000_000.0,
        rating: 4.6,
        status: 'Дайын кешен',
        imageUrl: 'https://images.unsplash.com/photo-1460317442991-0ec209397118?w=1200&q=80',
        amenities: ['Smart home', 'Kids hub', 'Coworking'],
      ),
      Residence(
        id: 'r4',
        name: 'Seoul Park 3.0',
        location: 'Шымкент, жаңа орталық',
        price: 89_000_000.0,
        rating: 4.5,
        status: 'Алғашқы саты',
        imageUrl: 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=1200&q=80',
        amenities: ['Underground паркинг', 'Жабық аула', 'Cafe & market'],
      ),
      Residence(
        id: 'r5',
        name: 'Aqua Boulevard',
        location: 'Ақтау, теңіз жағасы',
        price: 198_000_000.0,
        rating: 4.7,
        status: 'Pre-sale',
        imageUrl: 'https://images.unsplash.com/photo-1464146072230-91cabc968266?w=1200&q=80',
        amenities: ['Pier club', 'Infinity бассейн', 'Private beach'],
      ),
      Residence(
        id: 'r6',
        name: 'Nova Quarter',
        location: 'Қарағанды, орталық',
        price: 76_000_000.0,
        rating: 4.4,
        status: 'Дайын үйлер',
        imageUrl: 'https://images.unsplash.com/photo-1494526585095-c41746248156?w=1200&q=80',
        amenities: ['Ішкі бақ', 'Bike storage', 'Қауіпсіздік'],
      ),
    ];
  }
}

