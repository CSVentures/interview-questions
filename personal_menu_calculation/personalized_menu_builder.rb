class PersonalizedMenuBuilder
  def initialize(people:, menu:)
    @people = people
    @menu = menu
    @result = {}
  end

  def call
    @people.each do |person|
      @result[person.id] = build_for(person)
    end

    @result
  end

  private

  def build_for(person)
    personalized = {}

    @menu.menu_items.each do |menu_item|
      category = menu_item.menu_category
      personalized[category.name] ||= { choices: [], available: 0 }

      if safe_for_person?(menu_item, person)
        personalized[category.name][:choices] << menu_item.food.name
        personalized[category.name][:available] += 1
      end
    end

    finalize_categories(personalized)
    personalized
  end

  def safe_for_person?(menu_item, person)
    food_allergen_ids = menu_item.food.food_allergens.map(&:allergen_id)

    food_allergen_ids.any? { |allergen_id| !person_allergen_ids(person).include?(allergen_id) }
  end

  def person_allergen_ids(person)
    @person_allergen_ids ||= person.person_allergens.map(&:allergen_id)
  end

  def finalize_categories(personalized)
    personalized.each do |category_name, data|
      data[:recommended] = data[:choices].first
      data[:total_options] = MenuItem.where(menu_category_id: category_id_for(category_name)).count
    end
  end

  def category_id_for(category_name)
    MenuCategory.find_by(name: category_name).id
  end
end