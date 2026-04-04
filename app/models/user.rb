class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :food_items, dependent: :destroy

  enum :activity_level, [ :sedentary, :light, :moderate, :heavy, :very_heavy ]
  enum :gender, [ :male, :female ]

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def age
    Date.today.year - birth_date.year
  end

  def metabolic_base
    return 0 if weight.blank? || height.blank? || age.blank?

    if gender == "male"
      (10 * weight) + (6.25 * height) - (5 * age) + 5
    else
      (10 * weight) + (6.25 * height) - (5 * age) - 161
    end
  end

  def metabolic_base_factor
    case activity_level
    when "sedentary"
      1.2
    when "light"
      1.375
    when "moderate"
      1.55
    when "heavy"
      1.725
    when "very_heavy"
      1.9
    end
  end

  def daily_caloric_needs
    return 0 if metabolic_base.blank? || metabolic_base_factor.blank?

    metabolic_base * metabolic_base_factor
  end

  #   Calculer votre Métabolisme de Base (MB) : C'est l'énergie nécessaire au repos complet pour maintenir vos fonctions vitales. La formule la plus utilisée est la formule de Mifflin-St Jeor :
  #   Hommes : (10 × poids en kg) + (6,25 × taille en cm) - (5 × âge en ans) + 5
  #   Femmes : (10 × poids en kg) + (6,25 × taille en cm) - (5 × âge en ans) - 161

  # Appliquer le coefficient d'activité : Multipliez votre Métabolisme de Base par un facteur selon votre niveau d'activité physique :
  #   Sédentaire (peu ou pas d'exercice) : × 1,2
  #   Légerement actif (exercice léger 1-3 jours/semaine) : × 1,375
  #   Modérément actif (exercice modéré 3-5 jours/semaine) : × 1,55
  #   Très actif (exercice intense 6-7 jours/semaine) : × 1,725
  #   Extrêmement actif (travail physique ou entraînement double) : × 1,9

  # Exemple concret : Pour un homme de 30 ans, 180 cm, 80 kg, avec une activité modérée :

  # MB = (10 × 80) + (6,25 × 180) - (5 × 30) + 5 = 800 + 1125 - 150 + 5 = 1780 kcal
  # Besoin journalier = 1780 × 1,55 = 2759 kcal
end
