<?php

use App\Http\Controllers\Api\AdminAnalyticsController;
use App\Http\Controllers\Api\AdminArticleController;
use App\Http\Controllers\Api\AdminAuditLogController;
use App\Http\Controllers\Api\AdminDoctorController;
use App\Http\Controllers\Api\AdminProductCategoryController;
use App\Http\Controllers\Api\AdminProductController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DataReviewController;
use App\Http\Controllers\Api\HospitalController;
use App\Http\Controllers\Api\HospitalEquipmentController;
use App\Http\Controllers\Api\HospitalIncubatorBookingController;
use App\Http\Controllers\Api\HospitalLifecycleController;
use App\Http\Controllers\Api\HospitalMessageController;
use App\Http\Controllers\Api\HospitalStaffController;
use App\Http\Controllers\Api\HospitalWorkspaceController;
use App\Http\Controllers\Api\IncubatorUnitController;
use App\Http\Controllers\Api\MedicalServiceController;
use App\Http\Controllers\Api\MobileAuthController;
use App\Http\Controllers\Api\MobileBookingController;
use App\Http\Controllers\Api\MobileCatalogController;
use App\Http\Controllers\Api\MobileCommunityController;
use App\Http\Controllers\Api\MobileDoctorController;
use App\Http\Controllers\Api\MobileHospitalController;
use App\Http\Controllers\Api\MobileMessageController;
use App\Http\Controllers\Api\MobileNewbornController;
use App\Http\Controllers\Api\MobilePatientProfileController;
use App\Http\Controllers\Api\PasswordController;
use App\Http\Controllers\Api\PublicArticleController;
use App\Http\Controllers\Api\PublicHospitalController;
use App\Http\Controllers\Api\PublicIncubatorBookingController;
use App\Http\Controllers\Api\UserAccountStatusController;
use Illuminate\Support\Facades\Route;

Route::prefix('mobile')->group(function () {
    Route::post('/register', [MobileAuthController::class, 'register'])->middleware('throttle:login');
    Route::post('/login', [MobileAuthController::class, 'login'])->middleware('throttle:login');
    Route::post('/forgot-password', [PasswordController::class, 'forgot'])->middleware('throttle:password-forgot');
    Route::post('/reset-password', [PasswordController::class, 'reset'])->middleware('throttle:password-reset');

    Route::get('/hospitals', [MobileHospitalController::class, 'index'])
        ->middleware('throttle:60,1');
    Route::get('/hospitals/{hospital}', [MobileHospitalController::class, 'show'])
        ->middleware('throttle:60,1');

    Route::get('/products', [MobileCatalogController::class, 'products'])
        ->middleware('throttle:60,1');
    Route::get('/products/{product}', [MobileCatalogController::class, 'product'])
        ->middleware('throttle:60,1');

    Route::get('/doctors', [MobileDoctorController::class, 'index'])
        ->middleware('throttle:60,1');
    Route::get('/doctors/{doctor}', [MobileDoctorController::class, 'show'])
        ->middleware('throttle:60,1');

    Route::middleware(['auth:sanctum', 'patient.active'])->group(function () {
        Route::get('/user', [MobileAuthController::class, 'user']);
        Route::get('/community/posts', [MobileCommunityController::class, 'index']);
        Route::post('/community/posts', [MobileCommunityController::class, 'store']);
        Route::get('/community/posts/{post}', [MobileCommunityController::class, 'show']);
        Route::post('/community/posts/{post}/comments', [MobileCommunityController::class, 'comment']);
        Route::post('/community/posts/{post}/like', [MobileCommunityController::class, 'toggleLike']);
        Route::post('/logout', [MobileAuthController::class, 'logout']);
        Route::patch('/profile', [MobileAuthController::class, 'updateProfile']);
        Route::patch('/password', [MobileAuthController::class, 'changePassword']);
        Route::get('/orders', [MobileCatalogController::class, 'orders']);
        Route::post('/orders', [MobileCatalogController::class, 'createOrder']);
        Route::get('/orders/{order}', [MobileCatalogController::class, 'order']);
        Route::get('/bookings', [MobileBookingController::class, 'index']);
        Route::post('/bookings', [MobileBookingController::class, 'store']);
        Route::get('/bookings/{booking}', [MobileBookingController::class, 'show']);
        Route::post('/bookings/{booking}/cancel', [MobileBookingController::class, 'cancel']);
        Route::post('/bookings/{booking}/documents', [MobileBookingController::class, 'uploadDocument']);
        Route::get('/bookings/{booking}/documents/{document}/download-url', [MobileBookingController::class, 'documentDownloadUrl']);
        Route::get('/messages/threads', [MobileMessageController::class, 'index']);
        Route::post('/messages/threads', [MobileMessageController::class, 'store']);
        Route::get('/messages/threads/{thread}', [MobileMessageController::class, 'show']);
        Route::post('/messages/threads/{thread}/messages', [MobileMessageController::class, 'send']);
        Route::post('/messages/threads/{thread}/read', [MobileMessageController::class, 'markRead']);
        Route::get('/patient-profile', [MobilePatientProfileController::class, 'show']);
        Route::patch('/patient-profile', [MobilePatientProfileController::class, 'update']);
        Route::get('/newborns', [MobileNewbornController::class, 'index']);
        Route::post('/newborns', [MobileNewbornController::class, 'store']);
        Route::get('/newborns/{newborn}', [MobileNewbornController::class, 'show']);
        Route::patch('/newborns/{newborn}', [MobileNewbornController::class, 'update']);
        Route::delete('/newborns/{newborn}', [MobileNewbornController::class, 'destroy']);
    });
});
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');
Route::post('/forgot-password', [PasswordController::class, 'forgot'])->middleware('throttle:password-forgot');
Route::post('/reset-password', [PasswordController::class, 'reset'])->middleware('throttle:password-reset');
Route::post('/hospitals', [HospitalController::class, 'register'])->middleware('throttle:login');
Route::post('/staff-invitations/accept', [HospitalStaffController::class, 'acceptInvitation'])
    ->middleware('throttle:login');

// Public, read-only data for the mobile app (approved hospitals only).
Route::get('/public/hospitals', [PublicHospitalController::class, 'index'])
    ->middleware('throttle:60,1');
Route::post('/public/incubator-bookings', [PublicIncubatorBookingController::class, 'store'])
    ->middleware('throttle:10,1');
Route::get('/public/articles', [PublicArticleController::class, 'index'])
    ->middleware('throttle:60,1');
Route::get('/public/articles/{article}', [PublicArticleController::class, 'show'])
    ->middleware('throttle:60,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', [AuthController::class, 'user']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::patch('/user/password', [PasswordController::class, 'change'])->middleware('account.active');
    Route::get('/hospital/lifecycle-status', [HospitalController::class, 'rejectedRegistrationStatus']);
    Route::get('/hospital/rejected-registration/profile', [HospitalController::class, 'rejectedRegistrationProfile']);
    Route::patch('/hospital/rejected-registration/profile', [HospitalController::class, 'updateRejectedRegistrationProfile']);
    Route::post('/hospital/rejected-registration/resubmit', [HospitalController::class, 'resubmitRejectedRegistration']);

    Route::middleware('account.active')->group(function () {
        Route::get('/hospitals', [HospitalController::class, 'index']);
        Route::get('/hospitals/{hospital}', [HospitalController::class, 'show']);
        Route::patch('/hospitals/{hospital}', [HospitalController::class, 'update']);

        Route::middleware('role.super_admin')->prefix('admin')->group(function () {
            Route::get('/analytics', AdminAnalyticsController::class);
            Route::get('/audit-logs', AdminAuditLogController::class);
            Route::get('/users', [UserAccountStatusController::class, 'index']);
            Route::get('/hospital-requests', [HospitalController::class, 'requests']);
            Route::post('/hospitals/{hospital}/approve', [HospitalController::class, 'approve']);
            Route::post('/hospitals/{hospital}/reject', [HospitalController::class, 'reject']);
            Route::post('/hospitals/{hospital}/suspend', [HospitalController::class, 'suspend']);
            Route::post('/hospitals/{hospital}/reactivate', [HospitalController::class, 'reactivate']);
            Route::get('/hospitals/{hospital}/accounts', [UserAccountStatusController::class, 'hospitalAccounts']);
            Route::get('/hospitals/{hospital}/users', [UserAccountStatusController::class, 'hospitalUsers']);
            Route::post('/hospitals/{hospital}/users/{user}/activate', [HospitalController::class, 'activateUser']);
            Route::get('/hospitals/{hospital}/lifecycle-history', [HospitalLifecycleController::class, 'history']);
            Route::get('/hospitals/{hospital}/user-status-history', [UserAccountStatusController::class, 'hospitalHistory']);
            Route::get('/data-reviews', [DataReviewController::class, 'adminIndex']);
            Route::get('/data-reviews/{submission}', [DataReviewController::class, 'adminShow']);
            Route::post('/data-reviews/{submission}/approve', [DataReviewController::class, 'approve']);
            Route::post('/data-reviews/{submission}/request-changes', [DataReviewController::class, 'requestChanges']);

            Route::get('/doctors', [AdminDoctorController::class, 'index']);
            Route::post('/doctors', [AdminDoctorController::class, 'store']);
            Route::patch('/doctors/{doctor}', [AdminDoctorController::class, 'update']);
            Route::patch('/doctors/{doctor}/status', [AdminDoctorController::class, 'updateStatus']);
            Route::delete('/doctors/{doctor}', [AdminDoctorController::class, 'destroy']);
            Route::get('/articles', [AdminArticleController::class, 'index']);
            Route::post('/articles', [AdminArticleController::class, 'store']);
            Route::get('/articles/{article}', [AdminArticleController::class, 'show']);
            Route::patch('/articles/{article}', [AdminArticleController::class, 'update']);
            Route::delete('/articles/{article}', [AdminArticleController::class, 'destroy']);
            Route::patch('/articles/{article}/publication', [AdminArticleController::class, 'updatePublication']);
            Route::get('/products', [AdminProductController::class, 'index']);
            Route::post('/products', [AdminProductController::class, 'store']);
            Route::patch('/products/{product}', [AdminProductController::class, 'update']);
            Route::patch('/products/{product}/status', [AdminProductController::class, 'updateStatus']);
            Route::delete('/products/{product}', [AdminProductController::class, 'destroy']);

            Route::get('/product-categories', [AdminProductCategoryController::class, 'index']);
            Route::post('/product-categories', [AdminProductCategoryController::class, 'store']);
            Route::patch('/product-categories/{productCategory}', [AdminProductCategoryController::class, 'update']);
            Route::delete('/product-categories/{productCategory}', [AdminProductCategoryController::class, 'destroy']);
        });

        Route::middleware('role.hospital')->prefix('hospital')->group(function () {
            Route::get('/workspace', HospitalWorkspaceController::class);
            Route::get('/incubator-bookings', [HospitalIncubatorBookingController::class, 'index']);
            Route::patch('/incubator-bookings/{booking}', [HospitalIncubatorBookingController::class, 'updateStatus']);
            Route::get('/messages', [HospitalMessageController::class, 'index']);
            Route::get('/messages/{thread}', [HospitalMessageController::class, 'show']);
            Route::post('/messages/{thread}/messages', [HospitalMessageController::class, 'send']);
            Route::post('/messages/{thread}/read', [HospitalMessageController::class, 'markRead']);
            Route::get('/data-reviews', [DataReviewController::class, 'hospitalIndex']);
            Route::post('/data-reviews/{type}/{recordId}', [DataReviewController::class, 'submit']);

            Route::get('/profile', [HospitalController::class, 'profile']);
            Route::patch('/profile', [HospitalController::class, 'updateProfile']);

            Route::get('/staff', [HospitalStaffController::class, 'index']);
            Route::post('/staff/invitations', [HospitalStaffController::class, 'invite']);
            Route::post('/staff/{staffId}/deactivate', [HospitalStaffController::class, 'deactivate']);
            Route::post('/staff/{staffId}/reactivate', [HospitalStaffController::class, 'reactivate']);

            Route::get('/equipment', [HospitalEquipmentController::class, 'index']);
            Route::post('/equipment', [HospitalEquipmentController::class, 'store']);
            Route::get('/equipment/{equipment}', [HospitalEquipmentController::class, 'show']);
            Route::patch('/equipment/{equipment}', [HospitalEquipmentController::class, 'update']);
            Route::delete('/equipment/{equipment}', [HospitalEquipmentController::class, 'destroy']);

            Route::get('/services', [MedicalServiceController::class, 'index']);
            Route::post('/services', [MedicalServiceController::class, 'store']);
            Route::get('/services/{medicalService}', [MedicalServiceController::class, 'show']);
            Route::patch('/services/{medicalService}', [MedicalServiceController::class, 'update']);
            Route::delete('/services/{medicalService}', [MedicalServiceController::class, 'destroy']);

            Route::get('/incubator-units', [IncubatorUnitController::class, 'index']);
            Route::get('/incubator-units/{incubatorUnit}', [IncubatorUnitController::class, 'show']);
            Route::post('/incubator-units', [IncubatorUnitController::class, 'store']);
            Route::patch('/incubator-units/{incubatorUnit}', [IncubatorUnitController::class, 'update']);
            Route::delete('/incubator-units/{incubatorUnit}', [IncubatorUnitController::class, 'destroy']);
        });
        Route::middleware('role.article_manager')->prefix('hospital')->group(function () {
            Route::get('/articles', [AdminArticleController::class, 'index']);
            Route::post('/articles', [AdminArticleController::class, 'store']);
            Route::get('/articles/{article}', [AdminArticleController::class, 'show']);
            Route::patch('/articles/{article}', [AdminArticleController::class, 'update']);
            Route::delete('/articles/{article}', [AdminArticleController::class, 'destroy']);
            Route::patch('/articles/{article}/publication', [AdminArticleController::class, 'updatePublication']);
        });

    });
});
