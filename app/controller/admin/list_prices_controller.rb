module Controller
  module Admin
    module ListPricesController

      def self.registered(app)

        #
        # List Prices page - Tarea 1: Mostrar precios de múltiples productos
        #
        app.get '/list_prices' do
          use_case = PageUseCase::ListPrices::PageListPricesUseCase.new(
            Repository::RentalLocationRepository.new, 
            logger
          )
          result = use_case.perform(params)

          @title = "Lista de Precios - MyBooking"

          if result.success?
            @rental_locations = result.data
            erb :list_prices
          else
            @message = result.message
            erb :error_page
          end
        end

      end
    end
  end
end