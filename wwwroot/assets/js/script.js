$(function () {
    $('.nav-btn').on('click', function () {
        $(this).toggleClass('open');
    });


    $("ul.list-unstyled").on("click", ".init", function () {
     $(this).closest("ul.list-unstyled").children('li.item-menu-login:not(.init)').toggle();
 });
       
        $('.toggle-nav').click(function () {
            $('body').toggleClass('show-nav');
        });
});