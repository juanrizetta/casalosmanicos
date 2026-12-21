// Casa Los Manicos - Configuration File
// Edit the values below to change the website content easily.

const CONFIG = {
    title: "Casa Los Manicos",
    tagline: "Tu Refugio en Moratalla",
    description: "Una casa de pueblo en pleno casco antiguo de Moratalla, a un paso del Castillo y con vistas a la sierra. Despierta frente al valle, pasea por sus calles empedradas y vuelve a un hogar que se siente como el tuyo. Encanto de pueblo, comodidades de hoy.",

    // Contact Information
    contact: {
        address: "Calle Luengo Bajo 20, Moratalla, Murcia",
        phone: "+34 711218967",
        email: "casalosmanicos@gmail.com",
        formspreeId: "xpqjggej"
    },

    // Services / Features (Carousels)
    sections: [
        {
            id: "servicios-interior",
            title: "El encanto de una casa de pueblo",
            text: "Una casa tradicional en el casco antiguo de Moratalla, reformada para que tengas todas las comodidades sin perder su esencia.",
            images: [
                "assets/interior_1.jpg",
                "assets/interior_2.jpg",
                "assets/interior_3.jpg",
                "assets/interior_4.jpg",
                "assets/interior_5.jpg",
                "assets/interior_6.png",
                "assets/interior_7.jpg",
                "assets/interior_8.jpg",
                "assets/room_1.jpg",
                "assets/room_2.jpg",
                "assets/room_3.jpg"
            ]
        },
        {
            id: "servicios-exterior",
            title: "Entorno Privado",
            text: "Un entorno idilico, donde disfrutar de la naturaleza y la tranquilidad.",
            images: [
                "assets/exterior_1.png",
                "assets/exterior_2.png",
                "assets/exterior_3.png",
                "assets/pueblo_1.webp",
                "assets/pueblo_2.webp"
            ]
        }
    ],

    // Pricing Information
    pricing: {
        title: "Tarifas y Disponibilidad",
        description: "Precio por noche para la casa completa. Limpieza, ropa de cama y toallas incluidas. Sin gastos extra.",
        // Each entry is a card: a title plus rows of { persons: label, price: value }
        seasons: [
            {
                name: "Precio por noche",
                ranges: [
                    { persons: "1 o 2 personas", price: "80 €" },
                    { persons: "3 personas", price: "100 €" },
                    { persons: "4 personas", price: "115 €" },
                    { persons: "5 personas", price: "130 €" },
                    { persons: "6 personas", price: "140 €" }
                ]
            },
            {
                name: "Descuentos",
                ranges: [
                    { persons: "4 o 5 noches", price: "−10 %" },
                    { persons: "6 noches o más", price: "−15 %" }
                ]
            },
            {
                name: "Condiciones",
                ranges: [
                    { persons: "Estancia mínima", price: "2 noches" },
                    { persons: "Fiestas y Navidad", price: "+25 €/noche" },
                    { persons: "Mascotas (consultar)", price: "20 €/estancia" },
                    { persons: "Fianza", price: "150 €" }
                ]
            }
        ],
        // Note shown below the cards; leave empty ("") to hide it
        footer: "Descuentos no aplicables en fiestas y Navidad. La fianza se paga a la llegada y se devuelve en 24-48 h, una vez comprobado que todo está correcto."
    },

    // Google Calendar Integration
    // You will need to provide your Google Calendar ID and an API Key.
    calendar: {
        show: false,
        googleCalendarId: "casalosmanicos@gmail.com",
        apiKey: "YOUR_GOOGLE_API_KEY"
    }
};
