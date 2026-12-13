module Nexum
  # Che cosa promette ogni adattatore di NEXUM. Chi lo include definisce:
  #   gateway        l'adattatore, con un dipendente dell'email `known_email`
  #   busy_period    un periodo in cui quel dipendente ha delle richieste
  #   free_period    un periodo in cui non ne ha
  #   draft          una bozza che NEXUM accetta, non ancora inviata
  module GatewayContract
    extend ActiveSupport::Concern

    included do
      test "contratto: trova il dipendente, con il fuso della sede (RF-105)" do
        assert_equal known_email, employee.email
        assert_predicate employee.id, :present?
        assert_predicate employee.time_zone, :present?
      end

      test "contratto: un'email sconosciuta non è un dipendente (RF-105)" do
        assert_raises(EmployeeNotFound) { gateway.find_employee("nessuno@example.com") }
      end

      test "contratto: l'elenco dà stato, collocazione nel tempo e quantità (RF-33, RF-34)" do
        requests = gateway.leave_requests(employee, period: busy_period)

        assert_not_empty requests
        requests.each do |request|
          assert_predicate request.status, :present?
          assert_predicate request.temporal_state, :present?
          assert_kind_of Numeric, request.quantity.hours
          assert request.period.overlaps?(busy_period)
        end
      end

      test "contratto: nessuna richiesta nel periodo è un elenco vuoto, non un errore (RF-37)" do
        assert_equal [], gateway.leave_requests(employee, period: free_period)
      end

      test "contratto: si rilegge una singola richiesta (RF-39)" do
        request = gateway.leave_requests(employee, period: busy_period).first

        assert_equal request.id, gateway.leave_request(employee, request.id).id
      end

      test "contratto: una richiesta inesistente è un errore riconoscibile (RF-38)" do
        assert_raises(RequestNotFound) { gateway.leave_request(employee, SecureRandom.uuid) }
      end

      test "contratto: l'anteprima dice quantità e stato, senza creare nulla (RF-47)" do
        preview = gateway.preview(employee, draft)

        assert_predicate preview.quantity.hours, :positive?
        assert_includes %w[pending approved], preview.status_on_create
        assert_equal [], gateway.leave_requests(employee, period: draft.period)
      end

      test "contratto: ripetere con la stessa chiave non crea una seconda richiesta (RF-53)" do
        key = SecureRandom.uuid
        digest = gateway.preview(employee, draft).digest

        first = gateway.submit(employee, draft, key:, digest:)
        second = gateway.submit(employee, draft, key:, digest:)

        assert_equal first.request.id, second.request.id
        assert_equal [ false, true ], [ first.replayed, second.replayed ]
      end

      test "contratto: un doppione con un'altra chiave è rifiutato e indica l'originale (RF-52)" do
        digest = gateway.preview(employee, draft).digest
        original = gateway.submit(employee, draft, key: SecureRandom.uuid, digest:).request

        error = assert_raises(Rejected) { gateway.submit(employee, draft, key: SecureRandom.uuid, digest:) }

        assert_equal [ "duplicate_request", original.id ], [ error.code, error.existing_request_id ]
      end

      test "contratto: se l'anteprima non vale più non si registra nulla (RF-50)" do
        assert_raises(PreviewChanged) { gateway.submit(employee, draft, key: SecureRandom.uuid, digest: "0" * 64) }
      end

      test "contratto: cancellare due volte non è un errore (RF-53, RF-54)" do
        digest = gateway.preview(employee, draft).digest
        id = gateway.submit(employee, draft, key: SecureRandom.uuid, digest:).request.id

        assert_not gateway.cancel(employee, id).already_cancelled
        assert gateway.cancel(employee, id).already_cancelled
        assert_raises(RequestNotFound) { gateway.leave_request(employee, id) }
      end
    end

    private

    def employee = @employee ||= gateway.find_employee(known_email)
  end
end
