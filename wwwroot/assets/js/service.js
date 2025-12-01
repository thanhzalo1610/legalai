/*!
 * mvc.plugin.js
 * jQuery plugin for ASP.NET MVC partial loading + EventBus
 * Style: jQuery Plugin (M4)
 * Cache: NONE (C4)
 * Author: YourName
 * Version: 1.0.0
 */
'use strict';
var mvc = {
    Init: function () {

    },
    LoadFormSearch: function (urls, data_raw, obj_chage) {
        $.ajax({
            url: urls,
            type: "Get",
            dataType: "HTML",
            data: data_raw,
            success: function (result) {
                if (result != "") {
                    $("#" + obj_chage).html(result).prop("disabled", false);

                }
            }, error: function (error) {
                console.log(error.responseble);
            }
        });
    }, RawData: function (urls, data_raw, obj_chage) {
        $.ajax({
            url: urls,
            type: "Get",
            dataType: "html",
            data: data_raw,
            success: function (data) {
                if (data != undefined && data != "") {
                    $('#' + obj_chage).html(data).prop("disabled", false);
                }
                console.log(data);
            }, error: function (error) {
                console.log(error);
            }
        });
    }
}

$('#category').change(function () {
    var cat = $('#category').find(":selected").attr('data-select');
    mvc.RawData("/select-law", { type: $('#category').attr('data-category'), parent: cat }, "relate_to")
});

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
        newItem.find('.form-select-custom').select2({
            placeholder: $(this).data("placeholder") || "Select",
            allowClear: true
        });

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
$("#butonloadding").click(function (e) {
    e.preventDefault();

   

        var $btn = $(this);
        var form = $("#myform")[0];
        $btn.prop('disabled', true)
            .addClass('uploading');
        var formData = new FormData(form); // lấy tất cả input + list + file

        // Nếu muốn chắc chắn, append file input multiple
        var files = $("#dragandrophandler span label input")[0].files;
        for (var i = 0; i < files.length; i++) {
            formData.append("uploadedFiles", files[i]);
        }

        // Hiển thị loading
        $("#LoadingElement").show();
        $btn.prop('disabled', true).addClass('uploading');

        $.ajax({
            url: form.action, // Hoặc '/lawyer/register-lawyer'
            type: "POST",
            data: formData,
            contentType: false,
            processData: false,
            beforeSend: function () {
                OnBegin();
            },
            success: function (response) {
                OnSuccess(response);
            },
            error: function (xhr, status, error) {
                OnFailure(xhr, status, error);
            },
            complete: function () {
                OnComplete($btn);
            }
        });
});

function OnBegin() {
    console.log("Form submission started");
}

function OnSuccess(response) {
    console.log("Form submitted successfully", response);
    alert("Form submitted successfully!");
}

function OnFailure(xhr, status, error) {
    console.error("Form submission failed", error);
    alert("Submit failed!");
}

function OnComplete() {
    console.log("Form submission complete");
    $("#LoadingElement").hide();
    $("#butonloadding").prop('disabled', false)
        .removeClass('uploading');
}
$("ul.list-unstyled").on("click", ".init", function () {
    $(this).closest("ul.list-unstyled").children('li.item-menu-login:not(.init)').toggle();
});
$('.owl-lawyer').owlCarousel({
    loop: true,
    margin: 10,
    nav: false,
    pagination: true,
    autoPlay: true,
    autoplayTimeout: 3000,
    responsive: {
        0: {
            items: 2
        },
        600: {
            items: 3
        },
        1000: {
            items: 5
        }
    }
}); $('.owl-service').owlCarousel({
    loop: true,
    margin: 10,
    nav: false,
    pagination: true,
    autoPlay: true,
    autoplayTimeout: 3000,
    responsive: {
        0: {
            items: 2
        },
        600: {
            items: 3
        },
        1000: {
            items: 4
        }
    }
});
$('.owl-logo').owlCarousel({
    loop: true,
    margin: 10,
    nav: false,
    pagination: true,
    autoPlay: true,
    autoplayTimeout: 3000,
    responsive: {
        0: {
            items: 2
        },
        600: {
            items: 3
        },
        1000: {
            items: 6
        }
    }
});
$('.toggle-nav').click(function () {
    $('body').toggleClass('show-nav');
});
mvc.Init();
