package uk.gov.hmcts.cp.config;

import org.junit.jupiter.api.Test;
import uk.gov.hmcts.cp.openapi.api.CourtHouseApi;
import uk.gov.hmcts.cp.openapi.api.CourtRoomApi;
import uk.gov.hmcts.cp.openapi.model.Address;
import uk.gov.hmcts.cp.openapi.model.CourtHouseResponse;
import uk.gov.hmcts.cp.openapi.model.CourtRoom;
import uk.gov.hmcts.cp.openapi.model.ErrorResponse;
import org.springframework.web.bind.annotation.RequestHeader;

import java.lang.reflect.Field;
import java.lang.reflect.Parameter;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

public class OpenApiObjectsTest {

    @Test
    void generated_error_response_should_have_expected_fields() {
        assertThat(ErrorResponse.class).hasDeclaredFields("error", "details", "message", "timestamp", "traceId");
    }

    @Test
    void generated_address_should_have_expected_fields() {
        assertThat(Address.class).hasDeclaredFields("address1", "address2", "postalCode", "country");
    }

    @Test
    void generated_court_house_should_have_expected_fields() {
        assertThat(CourtHouseResponse.class).hasDeclaredFields("courtHouseType", "courtHouseCode", "courtHouseName", "address");
    }

    @Test
    void generated_court_room_should_have_expected_fields() {
        assertThat(CourtRoom.class).hasDeclaredFields("courtRoomId", "courtRoomName");
    }

    @Test
    void generated_court_house_api_should_have_expected_methods() {
        assertThat(CourtHouseApi.PATH_GET_COURTHOUSE_BY_COURT_ID).isEqualTo("/courthouses/{court_id}");
        assertThat(CourtHouseApi.class).hasDeclaredMethods("getCourthouseByCourtId");
    }

    @Test
    void generated_court_room_api_should_have_expected_methods() {
        assertThat(CourtRoomApi.PATH_GET_COURTHOUSE_BY_COURT_ID_AND_COURT_ROOM_ID).isEqualTo("/courthouses/{court_id}/courtrooms/{court_room_id}");
        assertThat(CourtRoomApi.class).hasDeclaredMethods("getCourthouseByCourtIdAndCourtRoomId");
    }

    @Test
    void generated_api_methods_should_accept_an_optional_string_correlation_id_header() {
        final Map<Class<?>, String> operations = Map.of(
            CourtHouseApi.class, "getCourthouseByCourtId",
            CourtRoomApi.class, "getCourthouseByCourtIdAndCourtRoomId");
        for (final Map.Entry<Class<?>, String> operation : operations.entrySet()) {
            final Class<?> api = operation.getKey();
            final List<Parameter> correlationParams = Arrays.stream(api.getDeclaredMethods())
                .filter(method -> method.getName().equals(operation.getValue()))
                .flatMap(method -> Arrays.stream(method.getParameters()))
                .filter(param -> param.isAnnotationPresent(RequestHeader.class))
                .filter(param -> "X-Correlation-Id".equals(param.getAnnotation(RequestHeader.class).value()))
                .toList();
            assertThat(correlationParams).as(api.getSimpleName()).hasSize(1);
            assertThat(correlationParams.getFirst().getType()).isEqualTo(String.class);
            assertThat(correlationParams.getFirst().getAnnotation(RequestHeader.class).required()).isFalse();
        }
    }

    @Test
    void generated_error_response_timestamp_should_be_instant() throws Exception {
        Field timestampField = ErrorResponse.class.getDeclaredField("timestamp");

        assertThat(timestampField.getType())
                .as("timestamp field type")
                .isEqualTo(Instant.class);
    }
}
