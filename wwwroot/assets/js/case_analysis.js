$(document).ready(function () {

    let practiceIndex = $("#practice .practice-item").length || 1;
    let eduIndex = $("#educations .educations-item").length || 1;

    const practiceTemplate = $("#practice .practice-item:first").clone();
    const educationTemplate = $("#educations .educations-item:first").clone();

    // Remove Select2 markup in template
    practiceTemplate.find(".select2").remove();
    educationTemplate.find(".select2").remove();
    //practiceTemplate.find("select").removeClass("select2-hidden-accessible");
    //educationTemplate.find("select").removeClass("select2-hidden-accessible");

    // Init Select2 for existing items
    $('.form-select-custom').each(function () {
        $(this).select2({
            placeholder: $(this).data("placeholder") || "Select",
            allowClear: true
        });
    });

    // Add new item
    $("button#button-add-field").on("click", function () {
        const parent = $(this).attr("data-card");
        let newItem;

        if (parent === "educations") {
            newItem = educationTemplate.clone();
        } else {
            newItem = practiceTemplate.clone();
        }

        const index = parent === "educations" ? eduIndex : practiceIndex;

        // Gán index đúng chuẩn MVC
        newItem.find("input, select, textarea").each(function () {
            const oldName = $(this).attr("name");
            if (oldName) {
                const newName = oldName.replace(/\[\d*]/, `[${index}]`);
                $(this).attr("name", newName);
            }

            $(this).val(""); // reset
        });

        // Append
        newItem.hide().appendTo(`#${parent}`).fadeIn(300);

        // Re-init Select2
        if (newItem.find(".select2").length>0) {
            newItem.find('.form-select-custom').select2({
                placeholder: $(this).data("placeholder") || "Select",
                allowClear: true
            });
        }

        if (parent === "educations") eduIndex++;
        else practiceIndex++;
    });

    // Remove item
    $(document).on("click", ".remove-item", function () {
        const card = $(this).data("card");

        if ($(`.${card}-item`).length > 1) {
            cxDialog({
                info: 'Are you sure you want to delete?',
                ok: () => $(this).closest(`.${card}-item`).fadeOut(300, function () { $(this).remove(); })
            });
        } else {
            cxDialog({ info: 'There must be at least one information' });
        }
    });
});
document.querySelectorAll('input[type="date"]').forEach(function (input) {
    input.addEventListener('focus', function () {
        this.showPicker(); // 👈 Mở popup lịch
    });
});