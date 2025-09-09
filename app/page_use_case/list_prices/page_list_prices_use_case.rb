module PageUseCase
  module ListPrices
    #
    # Page use case for List Prices - Tarea 1: Mostrar precios de múltiples productos
    #
    class PageListPricesUseCase

      Result = Struct.new(:success?, :authorized?, :data, :message, keyword_init: true)

      def initialize(rental_location_repository, logger)
        @rental_location_repository = rental_location_repository
        @logger = logger
      end

      def perform(params)
        processed_params = process_params(params)
        
        unless processed_params[:valid]
          return Result.new(success?: false, authorized?: true, message: processed_params[:message])
        end

        unless processed_params[:authorized]
          return Result.new(success?: true, authorized?: false, message: 'Not authorized')
        end

        # Load rental locations for the list prices page
        rental_locations = load_rental_locations
        @logger.info "PageListPricesUseCase - loaded #{rental_locations.size} rental locations for list prices"

        Result.new(success?: true, authorized?: true, data: rental_locations)
      end

      private

      def process_params(params)
        { valid: true, authorized: true }
      end

      def load_rental_locations
        @rental_location_repository.find_all(order: [:name.asc])
      end

    end
  end
end