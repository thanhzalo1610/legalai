var view = {
    Init: function () {

    },
    SearchLawyers: function (urls,data_models) {
        $.ajax({
            url: urls,
            type: "GET", // GET request, dữ liệu thường được gửi qua URL query string
            data: data_models, // Gửi dữ liệu như query string thay vì stringify JSON
            contentType: "application/json; charset=utf-8", // Thiết lập content type nếu server yêu cầu
            dataType: "html", // Trả về dữ liệu dưới dạng HTML
            success: function (data) {
                if (data != "") {
                    // Chèn nội dung HTML vào bảng
                    $("table tbody").html(data);
                }
            },
            error: function (xhr, status, error) {
                // Hiển thị lỗi nếu có, ví dụ lỗi server hoặc vấn đề mạng
                console.error("Error occurred: ", error);
                $("table tbody").html("<tr><td colspan='5'>Có lỗi xảy ra. Vui lòng thử lại sau.</td></tr>");
            }
        });
    }
}
view.Init();