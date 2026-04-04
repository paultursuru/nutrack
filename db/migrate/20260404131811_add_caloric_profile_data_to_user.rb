class AddCaloricProfileDataToUser < ActiveRecord::Migration[8.1]
  def change
    # Hommes : (10 × poids en kg) + (6,25 × taille en cm) - (5 × âge en ans) + 5
    # Femmes : (10 × poids en kg) + (6,25 × taille en cm) - (5 × âge en ans) - 161
    # Ratio :niveau d'activité physique
    add_column :users, :weight, :integer
    add_column :users, :height, :integer
    add_column :users, :birth_date, :date
    add_column :users, :activity_level, :integer # will be an enum
    add_column :users, :gender, :integer # will be an enum
  end
end
